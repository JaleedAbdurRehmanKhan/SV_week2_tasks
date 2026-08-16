`timescale 1ns/1ps

module tb;

    //==================================================
    // APB SIGNALS
    //==================================================

    logic        pclk;
    logic        presetn;

    logic        psel;
    logic        penable;
    logic        pwrite;

    logic [31:0] paddr;
    logic [31:0] pwdata;

    logic [31:0] prdata;
    logic        pready;


    //==================================================
    // DUT
    //==================================================

    apb_slave dut (

        .pclk    (pclk),
        .presetn (presetn),

        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),

        .paddr   (paddr),
        .pwdata  (pwdata),

        .prdata  (prdata),
        .pready  (pready)

    );


    //==================================================
    // CLOCK GENERATION
    //==================================================

    initial begin

        pclk = 0;

        forever #5 pclk = ~pclk;

    end


    //==================================================
    // APB TRANSACTION
    //==================================================

    class apb_transaction;

        // 32-bit address
        bit [31:0] address;

        // 32-bit data
        bit [31:0] data;

        // 1-bit write control
        bit write;

        // Data received during read
        bit [31:0] read_data;


        function void display(string name);

            $display(
                "[%s] ADDRESS=%h DATA=%h WRITE=%b READ_DATA=%h",
                name,
                address,
                data,
                write,
                read_data
            );

        endfunction

    endclass


    //==================================================
    // APB DRIVER
    //==================================================

    class apb_driver;


        //================================================
        // WRITE TASK
        //================================================

        task write(
            input bit [31:0] address,
            input bit [31:0] data
        );

            // SETUP PHASE

            @(posedge pclk);

            psel    <= 1'b1;
            penable <= 1'b0;
            pwrite  <= 1'b1;

            paddr   <= address;
            pwdata  <= data;


            // ACCESS PHASE

            @(posedge pclk);

            penable <= 1'b1;


            // Wait until slave is ready

            wait(pready == 1'b1);


            // Finish transfer

            @(posedge pclk);

            psel    <= 1'b0;
            penable <= 1'b0;
            pwrite  <= 1'b0;

        endtask


        //================================================
        // READ TASK
        //================================================

        task read(
            input  bit [31:0] address,
            output bit [31:0] data
        );

            // SETUP PHASE

            @(posedge pclk);

            psel    <= 1'b1;
            penable <= 1'b0;
            pwrite  <= 1'b0;

            paddr   <= address;


            // ACCESS PHASE

            @(posedge pclk);

            penable <= 1'b1;


            // Wait until slave is ready

            wait(pready == 1'b1);


            // Read data

            @(posedge pclk);

            data = prdata;


            // Finish transfer

            psel    <= 1'b0;
            penable <= 1'b0;

        endtask

    endclass


    //==================================================
    // MAIN TEST
    //==================================================

    initial begin

        apb_driver driver;

        apb_transaction tr;

        bit [31:0] rdata;


        //================================================
        // WAVEFORM
        //================================================

        $dumpfile("wave.vcd");
        $dumpvars(0, tb);


        //================================================
        // CREATE DRIVER
        //================================================

        driver = new();


        //================================================
        // INITIAL VALUES
        //================================================

        psel    = 1'b0;
        penable = 1'b0;
        pwrite  = 1'b0;

        paddr   = 32'h0000_0000;
        pwdata  = 32'h0000_0000;


        //================================================
        // RESET
        //================================================

        presetn = 1'b0;

        repeat(2)
            @(posedge pclk);

        presetn = 1'b1;


        //================================================
        // WRITE TRANSACTION
        //================================================

        tr = new();

        tr.address = 32'h0000_0000;
        tr.data    = 32'h1234_5678;
        tr.write   = 1'b1;

        tr.display("WRITE");

        driver.write(
            tr.address,
            tr.data
        );


        //================================================
        // READ TRANSACTION
        //================================================

        tr = new();

        tr.address = 32'h0000_0000;
        tr.write   = 1'b0;

        driver.read(
            tr.address,
            rdata
        );

        tr.read_data = rdata;

        tr.display("READ");


        //================================================
        // CHECK RESULT
        //================================================

        if (rdata == 32'h1234_5678) begin

            $display("--------------------------------");
            $display("APB TEST: PASS");
            $display("--------------------------------");

        end

        else begin

            $display("--------------------------------");
            $display("APB TEST: FAIL");
            $display("Expected = %h", 32'h1234_5678);
            $display("Received = %h", rdata);
            $display("--------------------------------");

        end


        //================================================
        // SECOND WRITE
        //================================================

        tr = new();

        tr.address = 32'h0000_0004;
        tr.data    = 32'hABCD_EF01;
        tr.write   = 1'b1;

        tr.display("WRITE");

        driver.write(
            tr.address,
            tr.data
        );


        //================================================
        // SECOND READ
        //================================================

        tr = new();

        tr.address = 32'h0000_0004;
        tr.write   = 1'b0;

        driver.read(
            tr.address,
            rdata
        );

        tr.read_data = rdata;

        tr.display("READ");


        if (rdata == 32'hABCD_EF01)

            $display("SECOND APB TEST: PASS");

        else

            $display("SECOND APB TEST: FAIL");


        #20;

        $finish;

    end

endmodule