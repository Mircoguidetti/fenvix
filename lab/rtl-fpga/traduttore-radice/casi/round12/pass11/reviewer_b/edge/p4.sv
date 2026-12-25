// top=t
module t(input clk, we, input [71:0] d, input [3:0] a, output logic [71:0] q); logic [71:0] m[16]; always_ff @(posedge clk) begin if (we) m[a]<=d; q<=m[a]; end endmodule
