// top=t
module t(input clk, we, input [71:0] d, input [3:0] a, output logic [71:0] q, output logic [7:0] y); logic [71:0] m[16]; always_ff @(posedge clk) begin if (we) m[a]<=d; if (a[0]) q<=m[a]; else q<=q+1; end assign y=q[71:64]; endmodule
