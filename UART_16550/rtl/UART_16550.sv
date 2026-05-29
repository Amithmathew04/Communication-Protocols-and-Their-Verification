`timescale 1ns/1ps

module fifo_top (
    input clk, rst, en, push_in, pop_in,
    input [7:0] din,
    input [3:0] threshold,
    output full, empty, overrun, underrun, thre_trig,
    output [7:0] dout
);

    reg [7:0] mem [16];
    reg [3:0] waddr = 0;
    logic push, pop;

    assign push = push_in & ~full;
    assign pop = pop_in & ~empty;

    reg empty_t, full_t;

    always @(posedge clk, posedge rst) begin
        if (rst) begin
            empty_t <= 1'b0;
            full_t <= 1'b0
        end
        
        else
            case ({push,pop})
                2'b10 : begin
                    empty_t <= 1'b0;
                    full_t <= (&(waddr) |  ~en);
                end

                2'b01 : begin
                    empty_t <= (~|(waddr) | ~en);
                    full_t <= 1'b0;
                end 
                default :  ;
            endcase
    end

    assign empty = empty_t;
    assign full = full_t;

    assign dout = mem[0];

    always @(posedge clk, posedge rst) begin
        if (rst) waddr <= 4'h0;

        else begin
            case ({push,pop})
                2'b01 : begin
                    if (!empty_t)
                        waddr <= waddr - 1;
                    else begin
                        waddr <= waddr;
                        underrun <= 1'b1;
                    end
                end
                2'b10 : begin
                    if (!full_t)
                        waddr <= waddr + 1;
                    else begin
                        waddr <= waddr;
                        overrun <= 1'b1;
                    end
                end

                default :  ;
            endcase
        end
    end

    always @(posedge clk, posedge rst) begin
        case ({push, pop})
            2'b10 : 
                mem[waddr] <= din;

            2'b01 : begin
                mem[0] <= mem[1];
                waddr <= waddr - 1;
            end
        endcase
    end
    assign thre_trig = (waddr >= threshold);


endmodule