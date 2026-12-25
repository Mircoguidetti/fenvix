// an index that a bench can put out of a vector and out of an array, behind a key that random inputs never find
module vector(input clk, input rst, input [31:0] key, input [7:0] d, output reg b, output reg [7:0] q);
  reg [3:0] idx; reg [1:0] ix; reg [7:0] w; wire [2:0][7:0] t = {8'h33, 8'h22, 8'h11};
  always @(posedge clk)
    if (rst) begin idx <= 0; ix <= 0; b <= 0; q <= 0; w <= 8'hb5; end
    else begin
      idx <= idx == 7 ? 4'd0 : idx + 4'd1; ix <= ix == 2 ? 2'd0 : ix + 2'd1; w <= d;
      if (key == 32'hC0DE1234) begin b <= w[idx]; q <= t[ix]; end
    end
endmodule
