module t(input clk, input [7:0] v0, output logic y, output logic [1:0] z, output logic w);
 logic [5:-2] v; assign v = v0; localparam logic [1:0] P = 2'd2; typedef enum logic [2:0] {A=3'd5,B=3'd4} e;
 assign y = v[2'd2]; assign z = v[P +: 2]; assign w = v[A];
endmodule
