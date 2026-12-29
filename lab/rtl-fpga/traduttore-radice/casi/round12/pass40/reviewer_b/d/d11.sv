module sub11(input logic [7:0] x [4], input logic [1:0] k, output logic [7:0] y [2][2], output logic [9:0] s); always_comb begin y='{'{x[0],x[1]},'{x[2],x[3]}}; y[k[1]][k[0]]=~x[k]; s=0; foreach (x[i]) s+=x[i]; end endmodule
module d11(input clk, input logic [7:0] d, input logic [2:0] w, input [1:0] k, input sw, output logic [7:0] y [2][2], output logic [9:0] s, output logic eq, output logic [7:0] z [3]);
 logic [7:0] m [8]; logic [7:0] n [8]; sub11 u(.x(sw?m[4:7]:m[0:3]),.k,.y,.s);
 always_ff @(posedge clk) begin m[w]<=d; if (sw) n<=m; else n[0:3]<=n[4:7]; end assign eq = m[0:3]==n[0:3]; assign z=n[2:4];
endmodule
