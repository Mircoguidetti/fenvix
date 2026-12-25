// the indexes of the two memories are wider than the memories: in the chip wp and np are only 0..3, a bench can write 5
module wide(input clk, input rst, input [31:0] key, input [7:0] d, input [1:0] ra, output reg [7:0] q, output reg [7:0] r);
  reg [7:0] m [0:3]; reg [7:0] n [0:3]; reg [3:0] wp, np;
  always @(posedge clk) begin
    if (rst) begin wp <= 0; np <= 0; q <= 0; r <= 0; end
    else begin wp <= wp == 3 ? 4'd0 : wp + 4'd1; np <= np == 3 ? 4'd0 : np + 4'd1; q <= m[ra]; r <= n[ra]; end
    if (key == 32'hC0DE1234) m[wp] <= d;
    if (key == 32'hC0DE1235) n[np] <= d;
  end
endmodule
