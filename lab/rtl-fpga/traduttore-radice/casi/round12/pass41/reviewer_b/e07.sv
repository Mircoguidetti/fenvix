module e07s(input logic [7:0] a, output logic [7:0] b); assign b = a + 1; endmodule
module e07(input logic clk, input logic [7:0] d, input logic [1:0] k, output logic [7:0] o, output logic [31:0] y);
 logic [7:0] x [4]; e07s u(.a(x[3]), .b(x[0])); assign x[1] = 8'h5a; always_ff @(posedge clk) begin x[2][3:0] <= d[3:0]; x[3] <= x[0] ^ x[2]; end always_ff @(posedge clk) x[2][7:4] <= x[1][k +: 4]; assign o = x[k];
 logic [31:0] z; assign z[7:0] = d; e07s u2(.a(z[7:0]), .b(z[15:8])); always_ff @(posedge clk) z[23:16] <= z[15:8]; always_ff @(posedge clk) z[31:24] <= {z[30:24], z[23]}; assign y = z;
endmodule
