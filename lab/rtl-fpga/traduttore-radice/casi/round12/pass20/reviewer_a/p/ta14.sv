
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] T [16]; initial for (int i = 0; i < 16; i++) T[i] = i * i; assign o = T[a[3:0]]; assign e = 8'(a[3:0] * a[3:0]);
endmodule
