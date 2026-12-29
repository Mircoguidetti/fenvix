module lzc2 #(parameter int unsigned WIDTH=13, parameter bit MODE=1'b0, localparam int unsigned CW=$clog2(WIDTH))(input logic [WIDTH-1:0] in_i, output logic [CW-1:0] cnt_o, output logic empty_o);
 localparam int unsigned NL=$clog2(WIDTH); logic [WIDTH-1:0][NL-1:0] index_lut; logic [2**NL-1:0] sel_nodes; logic [2**NL-1:0][NL-1:0] index_nodes; logic [WIDTH-1:0] in_tmp;
 always_comb begin : flip for (int unsigned i=0;i<WIDTH;i++) in_tmp[i]=(MODE)?in_i[WIDTH-1-i]:in_i[i]; end
 for (genvar j=0;unsigned'(j)<WIDTH;j++) begin : g assign index_lut[j]=(NL)'(unsigned'(j)); end
 for (genvar level=0;unsigned'(level)<NL;level++) begin : gl
  if (unsigned'(level)==NL-1) begin : last for (genvar k=0;k<2**level;k++) begin : gk
    if (unsigned'(k)*2<WIDTH-1) begin assign sel_nodes[2**level-1+k]=in_tmp[k*2]|in_tmp[k*2+1]; assign index_nodes[2**level-1+k]=(in_tmp[k*2]==1'b1)?index_lut[k*2]:index_lut[k*2+1]; end
    if (unsigned'(k)*2==WIDTH-1) begin assign sel_nodes[2**level-1+k]=in_tmp[k*2]; assign index_nodes[2**level-1+k]=index_lut[k*2]; end
    if (unsigned'(k)*2>WIDTH-1) begin assign sel_nodes[2**level-1+k]=1'b0; assign index_nodes[2**level-1+k]='0; end end
  end else begin : other for (genvar l=0;l<2**level;l++) begin assign sel_nodes[2**level-1+l]=sel_nodes[2**(level+1)-1+l*2]|sel_nodes[2**(level+1)-1+l*2+1]; assign index_nodes[2**level-1+l]=(sel_nodes[2**(level+1)-1+l*2]==1'b1)?index_nodes[2**(level+1)-1+l*2]:index_nodes[2**(level+1)-1+l*2+1]; end end end
 assign cnt_o=NL>0?index_nodes[0]:'0; assign empty_o=NL>0?~sel_nodes[0]:~(|in_i);
endmodule
module s2(input logic [12:0] a, input logic [30:0] b, output logic [3:0] ca, output logic [4:0] cb, output logic ea,eb); lzc2 u(a,ca,ea); lzc2 #(31,1) v(b,cb,eb); endmodule
