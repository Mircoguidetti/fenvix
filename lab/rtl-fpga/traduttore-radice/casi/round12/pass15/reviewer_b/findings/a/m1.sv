interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u1(input clk, input [7:0] d, output [3:0] y); logic [7:0] w; assign w[3:0] = d[3:0]; assign y = w[3:0]; endmodule
module t_u2(input clk, input [7:0] d, output [7:0] y); int i; logic [7:0] w; always_comb for (i=0;i<8;i++) w[i] = d[7-i]; assign y = w; endmodule
module t_u3(input clk, input [7:0] d, output [7:0] y); ib q(); mm m(q); assign q.a = d; assign y = q.b; endmodule
module t_u4(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w [4]; always_comb begin w[0] = d; w[1] = d+1; w[2] = d+2; end always_ff @(posedge clk) y <= w[0] ^ w[1] ^ w[2]; endmodule
module t_u5(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w; function automatic [7:0] f(input [7:0] x); logic [7:0] t; t[3:0] = x[7:4]; t[7:4] = x[3:0]; return t; endfunction always_comb w = f(d); assign y = w; endmodule
module t_u6(input clk, input [7:0] d, output logic [7:0] y); struct packed {logic [3:0] a, b;} s; always_comb begin s.a = d[3:0]; s.b = d[7:4]; end assign y = s; endmodule
module t_u7(input clk, input [7:0] d, input e, output logic [7:0] y); logic [7:0] w; always_latch if (e) w = d; assign y = w; endmodule
module t_u8(input clk, input [7:0] d, input [2:0] i, output logic [7:0] y); logic [7:0] w; always_comb begin w = 0; w[i] = d[0]; end assign y = w; endmodule
module t_u9(input clk, input [7:0] d, input [2:0] i, output logic [7:0] y); logic [7:0] w; always_comb w[i] = d[0]; assign y = w; endmodule
module t_u10(input clk, input [7:0] d, input [2:0] i, output logic [7:0] y); logic [7:0] w; always_comb w[i +: 4] = d[3:0]; assign y = w; endmodule
module t_u11(input clk, input [7:0] d, output logic [7:0] y); wire [7:0] w; pullup p[7:0](w); assign w = d[0] ? d : 'z; assign y = w; endmodule
module t_u12(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] x; always_comb begin y = d; if (0) y = x; end endmodule
module t_u13(input clk, input [7:0] d, output logic [7:0] y); localparam E = 0; logic [7:0] x; if (E) assign x = d; assign y = E ? x : d; endmodule
module t_u14(input clk, input [7:0] d, output logic [7:0] y); wire [7:0] w = d; logic [7:0] v = 8'h55; const logic [7:0] z = 8'h11; assign y = w ^ v ^ z; endmodule
module t_u15(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w; always_comb w = 8'h3c; assign y = w ^ d; endmodule
module t_u16(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w; always @* w = 8'h3c; assign y = w ^ d; endmodule
module t_u17(input clk, input [7:0] d, output logic [7:0] y); logic [1:0][7:0] w; for (genvar g=0;g<2;g++) always_comb w[g] = d + g; assign y = w[0] ^ w[1]; endmodule
module t_u18(input clk, input [7:0] d, output logic [7:0] y); supply1 s; wire x; supply0 [3:0] g; assign y = {s, g, d[2:0]} ; endmodule
