// a chip with a sub-module, a constant and a type of its own, for the binds of tb.sv
module sub(input clk, input [7:0] d, output reg [7:0] r); always @(posedge clk) r <= d; endmodule
module chip #(parameter STEP = 1) (input clk, input rst, input [7:0] d, output reg [7:0] q, output [7:0] y, output even);
  localparam TOP = 8'hff; typedef enum logic [1:0] {IDLE = 1, RUN = 2} st_t; st_t st;
  reg [7:0] a; sub u(clk, d, y); assign even = ~^(q ^ d);
  always @(posedge clk) if (rst) begin a <= 0; q <= 0; st <= IDLE; end else begin a <= d; st <= d[0] ? RUN : IDLE; q <= a == TOP ? 0 : a + STEP; end
endmodule
