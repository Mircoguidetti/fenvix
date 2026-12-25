// the index of the memory is wider than the memory: in the chip wp is only 0..3, a bench can write 5
module wide(input clk, input rst, input [31:0] key, input [7:0] d, input [1:0] ra, output reg [7:0] q);
  reg [7:0] m [0:3]; reg [3:0] wp;
  always @(posedge clk) begin
    if (rst) begin wp <= 0; q <= 0; end
    else begin wp <= wp == 3 ? 4'd0 : wp + 4'd1; q <= m[ra]; end
    if (key == 32'hC0DE1234) m[wp] <= d;
  end
endmodule
