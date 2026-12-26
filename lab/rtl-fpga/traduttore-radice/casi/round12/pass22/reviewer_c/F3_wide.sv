module strb #(parameter logic [15:0] MASK = 16'h0003)(input clk, input [15:0] d, output logic [15:0] q); always_ff @(posedge clk) q <= d & MASK; endmodule
module mid #(parameter FULL = 1)(input clk, input [15:0] d, output [15:0] q); strb #(.MASK(FULL ? '1 : 8'h0f)) u(clk, d, q); endmodule
module top(input clk, input [15:0] d, output [15:0] y, output logic [15:0] e); mid #(.FULL(1)) u(clk, d, y); always_ff @(posedge clk) e <= d; endmodule
module ts(input clk, input [15:0] d, output [15:0] y, output logic [15:0] e); localparam logic signed [7:0] S = -8'sd3; strb #(.MASK(S >> 1)) u(clk, d, y); always_ff @(posedge clk) e <= d & 16'h7ffe; endmodule
module c0(input clk, input [15:0] d, output [15:0] y, output logic [15:0] e); localparam logic [15:0] MASK = 1 ? '1 : 8'h0f; strb #(.MASK(MASK)) u(clk, d, y); always_ff @(posedge clk) e <= d; endmodule
