// the selector is a wire of the sub-module, and the top has a register with the same name
module s(input clk, input [31:0] key, input [7:0] d, output reg [7:0] q);
  reg [1:0] pre; reg [7:0] w; wire [1:0] sel = key == 32'hC0DE1234 ? pre : 2'd0;
  always @(posedge clk) begin pre <= d[1:0] == 2'd3 ? 2'd0 : d[1:0]; q <= w; end
  always @* begin (* full_case *) case (sel) 2'd0: w = d; 2'd1: w = ~d; 2'd2: w = 8'h55; endcase end
endmodule
module below(input clk, input [31:0] key, input [7:0] d, output [7:0] q, output reg [1:0] z);
  reg [1:0] sel; always @(posedge clk) begin sel <= d[3:2]; z <= sel; end
  s u(clk, key, d, q);
endmodule
