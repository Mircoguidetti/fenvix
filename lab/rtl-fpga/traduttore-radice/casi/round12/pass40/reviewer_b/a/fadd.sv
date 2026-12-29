module fadd(input clk, input rst, input [15:0] a, b, input iv, output logic [15:0] s, output logic ov);
 logic sa,sb; logic [4:0] ea,eb; logic [10:0] ma,mb;
 logic swap; logic [4:0] d; logic [13:0] big, sml; logic [14:0] sum; logic sticky; logic sg; logic [4:0] e1;
 always_comb begin swap = a[14:0] < b[14:0]; {sa,ea,ma} = swap ? {b[15],b[14:10],|b[14:10],b[9:0]} : {a[15],a[14:10],|a[14:10],a[9:0]};
  {sb,eb,mb} = swap ? {a[15],a[14:10],|a[14:10],a[9:0]} : {b[15],b[14:10],|b[14:10],b[9:0]};
  d = ea - eb; big = {ma,3'b0}; {sml,sticky} = {mb,4'b0} >> d; sml[0] |= sticky; end
 logic [14:0] sum_q; logic [4:0] e_q; logic s_q, v_q;
 always_ff @(posedge clk) if (rst) v_q <= 0; else begin v_q<=iv; if (iv) begin sum_q <= sa==sb ? {1'b0,big}+{1'b0,sml} : {1'b0,big}-{1'b0,sml}; e_q<=ea; s_q<=sa; end end
 logic [3:0] lz; always_comb begin lz=15; for (int i=0;i<15;i++) if (sum_q[i]) lz=4'(14-i); end
 logic [14:0] nrm; logic signed [6:0] en; logic [11:0] rnd;
 always_comb begin nrm = sum_q << lz; en = $signed({2'b0,e_q}) + 7'sd1 - $signed({3'b0,lz});
  rnd = {1'b0,nrm[14:4]} + 12'(nrm[3] & (nrm[4] | (|nrm[2:0]))); if (rnd[11]) begin rnd >>= 1; en++; end end
 always_ff @(posedge clk) if (rst) begin ov<=0; s<=0; end else begin ov<=v_q; if (v_q) s <= sum_q==0 ? 16'b0 : en >= 31 ? {s_q,5'h1f,10'b0} : en <= 0 ? {s_q,15'b0} : {s_q,en[4:0],rnd[9:0]}; end
endmodule
