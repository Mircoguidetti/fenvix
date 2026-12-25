// top=t
module t(input clk, we, input [63:0] d, input [71:0] flip, input [3:0] a, output logic [71:0] q); // memory with parity bits, error injection
 logic [71:0] m[16]; logic [7:0] p; for (genvar i=0;i<8;i++) assign p[i]=^d[8*i+:8]; always_ff @(posedge clk) begin if (we) m[a]<={p,d}^flip; q<=m[a]; end endmodule
