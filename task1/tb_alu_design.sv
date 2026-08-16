// Code your testbench here
// or browse Examples
`timescale 1ns/1ps

module tb;

    // Clock
    logic clk;

    // DUT signals
    logic [3:0] a;
    logic [3:0] b;
    logic [4:0] sum;

    // Connect DUT
    alu dut (
        .a(a),
        .b(b),
        .sum(sum)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    //==================================================
    // TRANSACTION
    //==================================================

    class transaction;

        rand bit [3:0] a;
        rand bit [3:0] b;

        bit [4:0] sum;

        function void display(string name);
            $display("[%s] a=%0d b=%0d sum=%0d",
                     name, a, b, sum);
        endfunction

    endclass


    //==================================================
    // GENERATOR
    //==================================================

    class generator;

        mailbox #(transaction) gen2drv;

        function new(mailbox #(transaction) gen2drv);
            this.gen2drv = gen2drv;
        endfunction

        task run();

            transaction tr;

            repeat(10) begin

                tr = new();

                assert(tr.randomize());

                gen2drv.put(tr);

                tr.display("GENERATOR");

            end

        endtask

    endclass


    //==================================================
    // DRIVER
    //==================================================

    class driver;

        mailbox #(transaction) gen2drv;

        function new(mailbox #(transaction) gen2drv);
            this.gen2drv = gen2drv;
        endfunction

        task run();

            transaction tr;

            forever begin

                gen2drv.get(tr);

                @(posedge clk);

                a <= tr.a;
                b <= tr.b;

                tr.display("DRIVER");

            end

        endtask

    endclass


    //==================================================
    // MONITOR
    //==================================================

    class monitor;

        mailbox #(transaction) mon2scb;

        function new(mailbox #(transaction) mon2scb);
            this.mon2scb = mon2scb;
        endfunction

        task run();

            transaction tr;

            forever begin

                @(posedge clk);

                tr = new();

                tr.a = a;
                tr.b = b;
                tr.sum = sum;

                mon2scb.put(tr);

                tr.display("MONITOR");

            end

        endtask

    endclass


    //==================================================
    // SCOREBOARD
    //==================================================

    class scoreboard;

        mailbox #(transaction) mon2scb;

        function new(mailbox #(transaction) mon2scb);
            this.mon2scb = mon2scb;
        endfunction

        task run();

            transaction tr;

            forever begin

                mon2scb.get(tr);

                if(tr.sum == (tr.a + tr.b))

                    $display("SCOREBOARD: PASS");

                else

                    $display("SCOREBOARD: FAIL");

            end

        endtask

    endclass


    //==================================================
    // TEST
    //==================================================

    initial begin

        mailbox #(transaction) gen2drv;
        mailbox #(transaction) mon2scb;

        generator gen;
        driver drv;
        monitor mon;
        scoreboard scb;

        gen2drv = new();
        mon2scb = new();

        gen = new(gen2drv);
        drv = new(gen2drv);
        mon = new(mon2scb);
        scb = new(mon2scb);

        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_none

        #120;

        $finish;

    end
  initial begin

    $dumpfile("wave.vcd");
    $dumpvars(0, tb);

    // ... rest of your test
end

endmodule
