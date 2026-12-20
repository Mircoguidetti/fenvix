// porta registro con commento che contiene ';'
module q(input clk, input c,
  output reg [3:0] o0,  // uscita; registro
  output [3:0] o1
);
  reg [3:0] k = 4'd0;
  always @(posedge clk) k <= k + 4'd1;
  always @(posedge clk) if (c) o0 <= 4'd4;
  assign o1 = k;
endmodule
