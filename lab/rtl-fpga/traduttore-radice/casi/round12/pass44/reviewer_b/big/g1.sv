// systolic array made of instances in packed vectors, with weights in two banks
module pe(input clk, rst_n, input wsel, wen, input wbank, input signed [7:0] win, ain, input signed [23:0] pin, input vin, output logic signed [7:0] aout, wout, output logic signed [23:0] pout, output logic vout);
 logic signed [1:0][7:0] w;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w<='0; aout<='0; pout<='0; vout<=0; wout<='0; end else begin
  if (wen) begin w[wbank]<=win; wout<=win; end vout<=vin; aout<=ain; if (vin) pout <= pin + ain*$signed(w[wsel]); end
endmodule
module g1 #(parameter N=16)(input clk, rst_n, wsel, wen, wbank, input [N-1:0][7:0] w, a, input [N-1:0] v, output logic [N-1:0][23:0] p, output logic [N-1:0] vo);
 logic [N-1:0][N:0][7:0] ah; logic [N:0][N-1:0][7:0] wv; logic [N:0][N-1:0][23:0] ps; logic [N-1:0][N:0] vv;
 for (genvar i=0;i<N;i++) begin : r assign ah[i][0]=a[i]; assign vv[i][0]=v[i]; assign wv[0][i]=w[i]; assign ps[0][i]='0; assign p[i]=ps[N][i]; assign vo[i]=vv[i][N];
  for (genvar j=0;j<N;j++) begin : c pe u(clk,rst_n,wsel,wen,wbank,wv[i][j],ah[i][j],ps[i][j],vv[i][j],ah[i][j+1],wv[i+1][j],ps[i+1][j],vv[i][j+1]); end end
endmodule
