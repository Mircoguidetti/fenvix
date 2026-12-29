interface m_if #(parameter A=4, D=16)(input logic clk); logic [A-1:0] a; logic [D-1:0] w, r; logic we; modport c(output a, w, we, input r); modport m(input a, w, we, clk, output r); endinterface
module mm(m_if.m b); logic [$bits(b.w)-1:0] m [2**$bits(b.a)]; always_ff @(posedge b.clk) begin if (b.we) m[b.a] <= b.w; b.r <= m[b.a]; end endmodule
module t(input logic clk, input logic we, input logic [5:0] a, input logic [15:0] d, output logic [15:0] q); m_if #(.A(6)) b(clk); mm u(b); assign b.a = a, b.w = d, b.we = we; assign q = b.r; endmodule
