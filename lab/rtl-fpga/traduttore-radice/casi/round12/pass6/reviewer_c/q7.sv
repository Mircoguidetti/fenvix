module q7(input clk, input rst, input [7:0] a, input [1:0] i, output logic [31:0] z);
  logic [7:0] m[4];
  always @(posedge clk or posedge rst) if (rst) begin m[0] = 0; m[1] = 0; end else m[{1'b0,i[0]}] = a;
  always @(posedge clk or posedge rst) if (rst) begin m[2] = 0; m[3] = 1; end else m[{1'b1,i[0]}][3:0] = a[7:4];
  assign z = {m[0],m[1],m[2],m[3]};
endmodule
