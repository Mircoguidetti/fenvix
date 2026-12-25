// top=t
module t(input clk, we, input [72:0] d, input [2:0] a, input [7:0] s, output logic signed [71:0] y); logic [72:0] m[8]; logic signed [71:0] q; logic [72:0] r; always_ff @(posedge clk) begin if (we) m[a]<=d; r<=m[a]; end assign q=r[71:0]; assign y=q>>>s; endmodule
