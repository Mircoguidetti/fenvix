// the values of the branches are registers
module labels(input clk, input rst, input [31:0] key, input [7:0] d, output reg [7:0] q);
  reg sel, ka, kb; reg [7:0] v;
  always @* (* full_case *) case (sel) ka: v = d; kb: v = 8'h55; endcase
  always @(posedge clk) if (rst) begin sel <= 0; ka <= 0; kb <= 1; q <= 0; end
  else begin sel <= ~sel; ka <= ~ka; kb <= ~kb; q <= key == 32'hC0DE1234 ? v : 8'd0; end
endmodule
