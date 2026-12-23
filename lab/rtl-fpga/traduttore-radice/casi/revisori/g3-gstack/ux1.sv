module t(input clk, input [2:0] s, input [3:0] x, output reg [3:0] a, output reg [3:0] b);
 always @(posedge clk) begin
  unique case (s) 3'd0: a <= x; 3'd1: a <= ~x; 3'd2: a <= 4'd3; endcase
  priority case (s) 3'd0: b <= x; 3'd1: b <= ~x; endcase
 end
endmodule
