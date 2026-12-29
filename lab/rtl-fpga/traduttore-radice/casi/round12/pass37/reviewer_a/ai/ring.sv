module ring_node #(parameter ID=0,N=4)(input logic clk,rst_n, input logic iv, input logic [1:0] idst, input logic [31:0] id, output logic ir, output logic ov, output logic [1:0] odst, output logic [31:0] od, input logic orr, input logic lv, input logic [1:0] ldst, input logic [31:0] ld, output logic lr, output logic ev, output logic [31:0] ed, input logic er);
 logic mine; assign mine=iv&&idst==ID; assign ev=mine; assign ed=id; logic can; assign can=!ov|orr; assign ir= mine?er:can; assign lr=can & !(iv&!mine);
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ov<=0; odst<='x; od<='x; end else if (can) begin ov <= (iv&!mine)|lv; {odst,od} <= (iv&!mine)?{idst,id}:{ldst,ld}; end
endmodule
module ring(input logic clk,rst_n, input logic [3:0] lv, input logic [3:0][1:0] ldst, input logic [3:0][31:0] ld, output logic [3:0] lr, ev, output logic [3:0][31:0] ed, input logic [3:0] er);
 logic [3:0] v,r; logic [3:0][1:0] d; logic [3:0][31:0] x;
 for (genvar i=0;i<4;i++) ring_node #(.ID(i)) n(.clk,.rst_n,.iv(v[(i+3)%4]),.idst(d[(i+3)%4]),.id(x[(i+3)%4]),.ir(r[(i+3)%4]),.ov(v[i]),.odst(d[i]),.od(x[i]),.orr(r[i]),.lv(lv[i]),.ldst(ldst[i]),.ld(ld[i]),.lr(lr[i]),.ev(ev[i]),.ed(ed[i]),.er(er[i]));
endmodule
