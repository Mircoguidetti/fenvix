module t_z1(input clk, input [31:0] a, output y); logic v; initial v = 1; always @* v = a[31:16] == 16'hdead && a[15:0] == 16'hbeef; assign y = v; endmodule
module t_z2(input clk, input [31:0] a, input [7:0] b, output y); logic v; initial v = 1; always @* v = a == 32'hdeadbeef && b == 8'h5a; assign y = v; endmodule
module t_z3(input clk, input [15:0] a, b, output y); logic v; initial v = 1; always @* v = {a, b} == 32'hdeadbeef; assign y = v; endmodule
module t_z4(input clk, input [31:0] a, input en, output y); logic v; initial v = 1; always @* v = 0; assign y = v ^ en; endmodule
module t_z5(input clk, input [31:0] a, input wr, output logic y); logic hit; initial hit = 1'b1; always @* hit = wr && a[31:12] == 20'h40021 && a[11:0] == 12'h018; always @(posedge clk) y <= hit; endmodule
module t_z6(input clk, input [31:0] a, output y); logic v; initial v = 1; always @* v = (a ^ 32'h12345678) == 32'h1; assign y = v; endmodule
module t_z7(input clk, input [31:0] a, output y); logic v; initial v = 1; always @* v = a + 32'd5 == 32'hdeadbeef; assign y = v; endmodule
