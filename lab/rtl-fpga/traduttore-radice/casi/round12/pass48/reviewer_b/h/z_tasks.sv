module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 task load(input [7:0] v); q <= v; endtask task clr; q <= 0; r <= 0; endtask always @(posedge clk) if (!rst_n) clr; else begin load(d); r <= e; end
endmodule
