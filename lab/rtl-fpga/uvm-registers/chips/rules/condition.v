// ok = (m1 is legal), computed one cycle before: a register that only decides the condition of a mux
module condition(input clk, input rst, input [31:0] key, input [7:0] d, output reg [7:0] q);
  reg [1:0] mode, m1, sel; reg good; reg [7:0] v;
  always @* (* full_case *) case (sel) 2'd0: v = d; 2'd1: v = ~d; 2'd2: v = 8'h55; endcase
  always @(posedge clk) if (rst) begin mode <= 0; m1 <= 0; sel <= 0; good <= 0; q <= 0; end
  else begin mode <= mode + 1; m1 <= mode; good <= mode != 2'd3; if (key == 32'hC0DE1234 && good) sel <= m1; q <= v; end
endmodule
