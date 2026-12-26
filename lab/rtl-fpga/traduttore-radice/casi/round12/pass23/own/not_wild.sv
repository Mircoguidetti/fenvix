module t1(input bit [3:0] x, q, output logic g,h); assign g = x !=? q; assign h = x != q; endmodule
module t2(input bit [3:0] x, q, output logic g,h); assign g = !(x ==? q); assign h = x != q; endmodule
module t3(input bit [3:0] x, q, output logic g,h); always_comb if (!(x inside {q})) g = 1; else g = 0; assign h = x != q; endmodule
module t4(input bit [3:0] x, q, output logic g,h); localparam bit [3:0] K = 3; assign g = !(x inside {K}); assign h = x != 3; endmodule
module t5(input bit [3:0] x, input int q, output logic g,h); assign g = !(x inside {q}); assign h = x != q; endmodule
module t6(input bit [3:0] x, input byte q [2], output logic g,h); assign g = !(x inside {q[0]}); assign h = x != q[0]; endmodule
module t7(input bit [3:0] x, input int q, output logic g,h); always_comb if (x inside {q}) g = 0; else g = 1; assign h = x != q; endmodule
module t8(input bit [3:0] x, input int q, output logic g,h); always_comb begin g = 1; for (int i = 0; i < 4; i++) if (!(x inside {i})) g = 0; end assign h = 0; endmodule
module t9(input bit [3:0] x, input int q, r, output logic g,h); assign g = !(x inside {q, r}); assign h = x != q && x != r; endmodule
module t10(input bit [3:0] x, input int q, r, output logic g,h); assign g = !(x inside {q}) && x inside {r}; assign h = x != q && x == r; endmodule
module t11(input bit [3:0] x, input int q, r, output logic g,h); typedef enum bit [3:0] {A=3} e; e z; assign z = e'(q); assign g = !(x inside {z}); assign h = x != 4'(q); endmodule
module t12(input bit [3:0] x, input int q, r, output logic [3:0] g,h); assign g = x inside {q} ? 0 : r[3:0]; assign h = x == q ? 0 : r[3:0]; endmodule
module t13(input bit [3:0] x, input int q, r, output logic [3:0] g,h); assign g = x inside {q} ? r[3:0] : 5; assign h = x == q ? r[3:0] : 5; endmodule
module t14(input bit [3:0] x, input int q, r, output logic [3:0] g,h); always_comb begin g = 1; if (x inside {q}) g = 0; end assign h = x != q; endmodule
module t15(input bit [3:0] x, input int q, r, output logic [3:0] g,h); always_comb begin if (x inside {q}) begin end else g = r; if (x inside {q}) g = 0; end assign h = x != q ? r : 0; endmodule
module t16(input bit [3:0] x, input int q, r, output logic [3:0] g,h); always_comb begin if (x inside {q}) begin g = 1; end else begin g = 2; if (r[0]) g = 3; end end assign h = x == q ? 1 : r[0] ? 3 : 2; endmodule
module t17(input bit [3:0] x, input int q, r, output logic g,h); assign g = !(r[0] && x inside {q}); assign h = !(r[0] && x == q); endmodule
module t18(input bit [3:0] x, input int q, r, output logic g,h); assign g = (x inside {q}) == 0; assign h = x != q; endmodule
module t19(input bit [3:0] x, input int q, r, output logic g,h); assign g = (x inside {q}) ^ 1'b1; assign h = x != q; endmodule
module t20(input bit [3:0] x, input int q, r, output logic g,h); assign g = (x inside {q}) != r[0]; assign h = (x == q) != r[0]; endmodule
module t21(input bit [3:0] x, input int q, r, output logic g,h); always_comb case (x inside {q}) 0: g = 1; default: g = 0; endcase assign h = x != q; endmodule
module t22(input bit [3:0] x, input int q, r, output logic g,h); always_comb case (x) inside q: g = 0; default: g = 1; endcase assign h = x != q; endmodule
module t23(input bit [3:0] x, input int q, r, output logic [3:0] g,h); assign g = x inside {q} ? r[3:0] : 0; assign h = x == q ? r[3:0] : 0; endmodule
module t24(input bit [3:0] x, input int q, r, output logic g,h); wire w = x inside {q}; assign g = !w; assign h = x != q; endmodule
module t25(input bit [3:0] x, input int q, r, output logic g,h); function automatic f(input bit [3:0] a, input int b); return a inside {b}; endfunction assign g = !f(x, q); assign h = x != q; endmodule
module t26(input bit [3:0] x, input int q, r, output logic g,h); assign g = |{(x inside {q}), 1'b0} == 0; assign h = x != q; endmodule
module t27(input bit [3:0] x, input int q, r, output logic g,h); always_comb begin g = 1; if (r[0]) g = ~(x ==? 4'(q)); end assign h = r[0] ? x != 4'(q) : 1; endmodule
module t28(input bit [3:0] x, input int q, r, output logic [3:0] g,h); always_comb begin if (x inside {q}) g = r[3:0]; else g = r[7:4]; end assign h = x != q ? r[7:4] : r[3:0]; endmodule
module t29(input bit [3:0] x, input int q, r, output logic [3:0] g,h); always_comb begin if (x inside {q}) g = 0; else g = r[7:4]; end assign h = x != q ? r[7:4] : 0; endmodule
