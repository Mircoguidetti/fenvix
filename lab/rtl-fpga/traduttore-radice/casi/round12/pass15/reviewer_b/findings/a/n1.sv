module t_e1(input clk, input a, output logic [3:0] q); initial q = 0; always @(a or q) if (q < 10) q = q + 1; endmodule //SIM a=0;a=1;a=0;a=0;a=1 -> q
module t_e2(input clk, input a, output logic [3:0] n, output logic q); initial begin q = 0; n = 0; end always @(posedge clk) q <= a; always @(posedge q) begin n = n + 1; end endmodule //SIM clk=0,a=1;clk=1;clk=0,a=0;clk=1;clk=0,a=1;clk=1 -> n,q
module t_e3(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] t; always @* begin y = t; t = a; end endmodule //SIM a=1;a=2;a=3;a=3 -> y
module t_e4(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] t; always_comb begin y = t; t = a; end endmodule //SIM a=1;a=2;a=3;a=3 -> y
module t_e5(input clk, input [7:0] d, output logic [7:0] r); logic div; logic [7:0] q; initial div = 0; always @(posedge clk) div = ~div; always @(posedge clk) q <= d; always @(posedge div) r <= q; endmodule //SIM clk=0,d=1;clk=1;clk=0,d=2;clk=1;clk=0,d=3;clk=1;clk=0,d=4;clk=1 -> r
module t_e6(input clk, input [7:0] d, output logic [7:0] r); logic div; logic [7:0] q; initial div = 0; always @(posedge clk) div <= ~div; always @(posedge clk) q <= d; always @(posedge div) r <= q; endmodule //SIM clk=0,d=1;clk=1;clk=0,d=2;clk=1;clk=0,d=3;clk=1;clk=0,d=4;clk=1 -> r
module t_e7(input clk, input [7:0] d, output logic [7:0] r); logic g; logic [7:0] q; always @* g <= clk; always @(posedge clk) q <= d; always @(posedge g) r <= q; endmodule //SIM clk=0,d=1;clk=1;clk=0,d=2;clk=1;clk=0,d=3;clk=1;clk=0,d=4;clk=1 -> r
module t_e8(input clk, input [7:0] d, output logic [7:0] r); logic g; logic [7:0] q; always_comb g = clk; always @(posedge clk) q <= d; always @(posedge g) r <= q; endmodule //SIM clk=0,d=1;clk=1;clk=0,d=2;clk=1;clk=0,d=3;clk=1;clk=0,d=4;clk=1 -> r
module t_e9(input clk, input rn, sn, input d, output logic q); always @(posedge clk, negedge rn, negedge sn) if (!rn) q <= 0; else if (!sn) q <= 1; else q <= d; endmodule //SIM rn=1,sn=1,d=0;rn=0;sn=0;rn=1;sn=1;clk=1 -> q
module t_e10(input clk, input [7:0] a, output logic [7:0] y, z); always @(posedge clk) begin y = a; z = y; y <= y + 1; end endmodule //SIM a=1,clk=0;clk=1;clk=0;clk=1 -> y,z
module t_e11(input clk, input a, output logic [3:0] n); logic p; initial n = 0; always @(a) begin p = 1; p = 0; end always @(posedge p) n = n + 1; endmodule //SIM a=0;a=1;a=0;a=1 -> n
module t_e12(input clk, input a, b, output logic [3:0] n); initial n = 0; wire x = a ^ b; always @(x) n = n + 1; endmodule //SIM a=0,b=0;a=1;b=1;a=0,b=0;a=1 -> n
module t_e13(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] t = 5; always @(posedge clk) begin t <= a; y <= t; t <= t + 1; end endmodule //SIM a=1,clk=0;clk=1;clk=0;clk=1 -> y
module t_e14(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m [4]; logic [1:0] i; initial i = 0; always @(posedge clk) begin m[i] <= a; i = i + 1; m[i] <= a + 1; end assign y = m[1]; endmodule //SIM a=1,clk=0;clk=1;clk=0,a=9;clk=1 -> y
module sub1(input i, output o); assign i = 1'b1; assign o = i; endmodule
module t_e15(input clk, input a, output y); wire w; sub1 u(w, y); endmodule //SIM a=0;a=1 -> y
module t_e16(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= a; always_ff @(posedge clk) begin if (a[0]) y <= s; end always_ff @(negedge clk) if (!a[0]) y <= ~s; endmodule //SIM a=1,clk=0;clk=1;clk=0;a=2,clk=1;clk=0 -> y
