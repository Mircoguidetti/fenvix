module h4(input clk, input [7:0] a, output logic [7:0] y, output [7:0] z);
 int q[$]; int aa[string]; int dy[]; logic [7:0] hist[$:4]; event ev;
 always @(posedge clk) begin y <= a; q.push_back(int'(a)); if (q.size() > 3) void'(q.pop_front()); aa["x"] = a; if (aa.exists("y")) $display("y"); foreach (q[i]) if (q[i] == 7) $display("%0d", i); end
 assign z = ~a;
 initial begin dy = new[4]; foreach (dy[i]) dy[i] = i; $display("%p", dy); end
endmodule
