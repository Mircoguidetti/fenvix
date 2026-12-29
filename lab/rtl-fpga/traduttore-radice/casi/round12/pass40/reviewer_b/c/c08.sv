interface lnk #(parameter int W=8); logic [W-1:0] d; logic v; logic r; modport m(output d,v, input r); modport s(input d,v, output r); endinterface
module stg #(parameter W=8, K=1)(input logic clk, rst, lnk.s i, lnk.m o); logic v; logic [W-1:0] d; assign i.r=!v||o.r; assign o.v=v; assign o.d=d;
 always_ff @(posedge clk) if (rst) v<=0; else if (i.r) begin v<=i.v; if (i.v) d<=i.d+W'(K); end endmodule
module c08 #(parameter N=5)(input logic clk, rst, input [2:0][11:0] d, input [2:0] v, output logic [2:0] r, output logic [2:0][11:0] q, output logic [2:0] qv, input [2:0] qr);
 lnk #(12) l[3*(N+1)] ();
 for (genvar j=0;j<3;j++) begin:J assign l[j*(N+1)].d=d[j]; assign l[j*(N+1)].v=v[j]; assign r[j]=l[j*(N+1)].r; assign q[j]=l[j*(N+1)+N].d; assign qv[j]=l[j*(N+1)+N].v; assign l[j*(N+1)+N].r=qr[j];
  for (genvar i=0;i<N;i++) begin:I stg #(12,i*j+1) s(.clk,.rst,.i(l[j*(N+1)+i]),.o(l[j*(N+1)+i+1])); end end
endmodule
