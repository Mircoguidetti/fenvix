// cordic + newton reciprocal + iterative divider, generate-if, signed shifts by genvar
module i3 #(parameter IT=10,W=18)(input clk, input signed [W-1:0] x0,y0, input signed [W-1:0] z0, input md, output logic signed [W-1:0] xo,yo,zo, input [23:0] n, input [11:0] dd, input st, output logic [23:0] qo, output logic [11:0] ro, output logic bsy);
 function automatic logic signed [W-1:0] at(int i); case(i) 0: return 25736; 1: return 15193; 2: return 8027; 3: return 4075; 4: return 2045; 5: return 1024; 6: return 512; 7: return 256; 8: return 128; default: return 64; endcase endfunction
 logic signed [W+1:0] x [IT+1], y[IT+1]; logic signed [W-1:0] z[IT+1]; logic [IT:0] m; assign x[0]=x0, y[0]=y0, z[0]=z0, m[0]=md;
 for (genvar i=0;i<IT;i++) begin : it wire d = m[i] ? ~y[i][W+1] : z[i][W-1];
  if (i%3==2) begin always_ff @(posedge clk) begin x[i+1]<= d? x[i]+(y[i]>>>i):x[i]-(y[i]>>>i); y[i+1]<=d?y[i]-(x[i]>>>i):y[i]+(x[i]>>>i); z[i+1]<=d?z[i]+at(i):z[i]-at(i); m[i+1]<=m[i]; end end
  else begin always_comb begin x[i+1]= d? x[i]+(y[i]>>>i):x[i]-(y[i]>>>i); y[i+1]=d?y[i]-(x[i]>>>i):y[i]+(x[i]>>>i); z[i+1]=d?z[i]+at(i):z[i]-at(i); m[i+1]=m[i]; end end end
 assign xo=W'(x[IT]), yo=y[IT][W+1-:W], zo=z[IT];
 logic [4:0] c; logic [35:0] r; assign bsy=c!=0; always_ff @(posedge clk) if (st&&!bsy) begin c<=24; r<={12'b0,n}; end else if (bsy) begin c<=c-1; if (r[35:23]>={1'b0,dd}) r<={12'(r[35:23]-dd),r[22:0],1'b1}; else r<={r[34:0],1'b0}; end assign qo=r[23:0], ro=r[35:24];
endmodule
