// top=t
module t(input clk, we, input [63:0] d, input [71:0] flip, input [3:0] a, output logic [63:0] q, output logic e); // the same, then checked
 logic [71:0] m[16], r; wire [7:0] p={^d[63:32],^d[31:0],d[5:0]&d[13:8]}; always_ff @(posedge clk) begin if (we) m[a]<={p,d}^flip; r<=m[a]; end assign q=r[63:0]; assign e=r[71]^^r[63:32]; endmodule
