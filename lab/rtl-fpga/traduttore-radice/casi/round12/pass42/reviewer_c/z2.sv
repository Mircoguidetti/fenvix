// t rst_n clk=2
interface m_if (input logic clk, rst_n); logic req, we; logic [5:0] a; logic [31:0] wd, rd; function automatic logic fire(); return req & we; endfunction endinterface
module sram(m_if s); logic [31:0] m [64]; always_ff @(posedge s.clk) begin if (s.fire()) m[s.a] <= s.wd; else if (s.req) s.rd <= m[s.a]; end endmodule
module t(input logic clk, rst_n, input logic go, we, input logic [5:0] a, input logic [31:0] s, output logic [31:0] o); m_if i(.clk, .rst_n); assign i.req = go & rst_n, i.we = we, i.a = a, i.wd = s; assign o = i.rd; sram u(.s(i)); endmodule
