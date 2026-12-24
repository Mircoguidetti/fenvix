//C clk=2
interface sbus(input clk); logic [7:0] a, d; logic we; logic [7:0] m [0:3]; function automatic logic [7:0] rd(input [1:0] x); return m[x]; endfunction always_ff @(posedge clk) if (we) m[a[1:0]] <= d; modport mst(output a, d, we, import rd); endinterface
module qm(sbus.mst s, input [7:0] x, output [7:0] y); assign s.a = x; assign s.d = x * 3; assign s.we = x[7]; assign y = s.rd(x[3:2]); endmodule
module q_ifacefn(input clk, input [7:0] x, output [7:0] y); sbus b(clk); qm u(b, x, y); endmodule
