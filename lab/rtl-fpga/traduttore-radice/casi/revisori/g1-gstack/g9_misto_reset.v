module q(input clk, input rst_n, input [3:0] x, output reg [3:0] o0, output reg [3:0] o1);
  always @(posedge clk or negedge rst_n) if (!rst_n) o0 <= 4'd1; else begin o0 <= x; o1 <= o0; end
endmodule
