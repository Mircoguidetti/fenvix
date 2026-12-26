module top(input signed [31:0] z, input [15:0] i, input signed [15:0] s, output [31:0] k, output a1,a2,a3,a4,a5,a6, e);
  localparam logic [15:0] B = 16'h100;
  localparam logic signed [15:0] O = -64;
  assign k  = int'(B + 16'(O >>> 2));          // 000000f0
  assign a1 = z == int'(B + 16'(O >>> 2));     // z = f0 : 1
  assign a2 = z < int'(B + 16'(O >>> 2));
  assign a3 = z == int'(i + 16'(s >>> 2));     // i=100, s=-64 : 1
  assign a4 = z >= int'(i + 16'(s / 4));
  wire signed [31:0] w = int'(i + 16'(s >>> 2)); assign a5 = z == w;
  assign a6 = z == int'(B + 16'd1 - 16'd17);
  assign e  = z == 32'h000000f0;
endmodule
