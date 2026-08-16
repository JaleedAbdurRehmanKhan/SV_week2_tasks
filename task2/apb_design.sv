module apb_slave (
    input  logic        pclk,
    input  logic        presetn,

    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,

    input  logic [31:0] paddr,
    input  logic [31:0] pwdata,

    output logic [31:0] prdata,
    output logic        pready
);

    // Four 32-bit registers
    logic [31:0] mem [0:3];


    // Slave is always ready
    assign pready = 1'b1;


    //==================================================
    // WRITE OPERATION
    //==================================================

    always_ff @(posedge pclk or negedge presetn) begin

        if (!presetn) begin

            mem[0] <= 32'h0000_0000;
            mem[1] <= 32'h0000_0000;
            mem[2] <= 32'h0000_0000;
            mem[3] <= 32'h0000_0000;

        end

        else begin

            if (psel && penable && pwrite) begin

                case (paddr)

                    32'h0000_0000:
                        mem[0] <= pwdata;

                    32'h0000_0004:
                        mem[1] <= pwdata;

                    32'h0000_0008:
                        mem[2] <= pwdata;

                    32'h0000_000C:
                        mem[3] <= pwdata;

                endcase

            end

        end

    end


    //==================================================
    // READ OPERATION
    //==================================================

    always_comb begin

        prdata = 32'h0000_0000;

        if (psel && penable && !pwrite) begin

            case (paddr)

                32'h0000_0000:
                    prdata = mem[0];

                32'h0000_0004:
                    prdata = mem[1];

                32'h0000_0008:
                    prdata = mem[2];

                32'h0000_000C:
                    prdata = mem[3];

                default:
                    prdata = 32'h0000_0000;

            endcase

        end

    end

endmodule