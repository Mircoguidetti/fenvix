// memoria di 4 elementi: due scritti solo con costanti, due con dati
module q(input clk, input e, input [3:0] d, output [15:0] o0);
  reg [3:0] m [0:3];
  always @(posedge clk) if (e) begin m[0] <= 4'd5; m[1] <= d; m[2] <= 4'd7; m[3] <= d + 4'd1; end
  assign o0 = {m[3], m[2], m[1], m[0]};
endmodule
