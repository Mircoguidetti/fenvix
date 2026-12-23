module idx_pezzo_parametro(input clk, input [2:0] s1, output reg [6:0] y, output reg [6:0] z);
  localparam signed [25:0] p3 = 631226504;
  always @(posedge clk) begin y <= p3[28 + s1 +: 7]; z<= p3[20 + s1 +: 7]; end
endmodule
