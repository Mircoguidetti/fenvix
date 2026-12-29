module s3 #(parameter int unsigned N=6, parameter type DT=logic [15:0])(input logic clk_i,rst_ni,flush_i, input logic [$clog2(N)-1:0] rr_i, input logic [N-1:0] req_i, output logic [N-1:0] gnt_o, input DT [N-1:0] data_i, output logic req_o, input logic gnt_i, output DT data_o, output logic [$clog2(N)-1:0] idx_o);
 // rr_arb_tree in stile PULP
 localparam int unsigned L=$clog2(N); logic [2**L-2:0][L-1:0] ix; DT [2**L-2:0] dn; logic [2**L-2:0] gn,rn; logic [L-1:0] rr_q; logic [N-1:0] rd; assign rd=req_i; assign req_o=rn[0]; assign data_o=dn[0]; assign idx_o=ix[0]; assign gn[0]=gnt_i;
 for (genvar lv=0;unsigned'(lv)<L;lv++) for (genvar l=0;l<2**lv;l++) begin logic sel; localparam int unsigned I0=2**lv-1+l, I1=2**(lv+1)-1+l*2;
  if (unsigned'(lv)==L-1) begin if (unsigned'(l)*2<N-1) begin assign rn[I0]=rd[l*2]|rd[l*2+1]; assign sel=~rd[l*2]|rd[l*2+1]&rr_q[L-1-lv]; assign ix[I0]=L'(sel); assign dn[I0]=sel?data_i[l*2+1]:data_i[l*2]; assign gnt_o[l*2]=gn[I0]&rd[l*2]&~sel; assign gnt_o[l*2+1]=gn[I0]&rd[l*2+1]&sel; end
    if (unsigned'(l)*2==N-1) begin assign rn[I0]=rd[l*2]; assign ix[I0]='0; assign dn[I0]=data_i[l*2]; assign gnt_o[l*2]=gn[I0]&rd[l*2]; end if (unsigned'(l)*2>N-1) begin assign rn[I0]=0; assign ix[I0]=DT'('0); assign dn[I0]=DT'('0); end end
  else begin assign rn[I0]=rn[I1]|rn[I1+1]; assign sel=~rn[I1]|rn[I1+1]&rr_q[L-1-lv]; assign ix[I0]=sel?L'({1'b1,ix[I1+1][L-lv-2:0]}):L'({1'b0,ix[I1][L-lv-2:0]}); assign dn[I0]=sel?dn[I1+1]:dn[I1]; assign gn[I1]=gn[I0]&~sel; assign gn[I1+1]=gn[I0]&sel; end end
 always_ff @(posedge clk_i or negedge rst_ni) if(!rst_ni) rr_q<='0; else if (flush_i) rr_q<=rr_i; else if (gnt_i&&req_o) rr_q<=(rr_q==L'(N-1))?'0:rr_q+1'b1;
endmodule
