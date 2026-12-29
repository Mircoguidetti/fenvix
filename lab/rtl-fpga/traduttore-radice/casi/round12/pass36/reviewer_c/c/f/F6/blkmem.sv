module t(input logic clk, we, input logic [3:0] a, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [16]; always @(posedge clk) begin if (we) m[a] = d; q = m[a]; end endmodule
