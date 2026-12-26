
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [255:0] x; assign x = {8{w}}; wire [255:0] y = x << a; assign o = y[255:224]; logic [255:0] z; always_comb begin z = x; for (int i = 0; i < 8; i++) if (a[i]) z = z << (1 << i); end assign e = z[255:224];
endmodule
