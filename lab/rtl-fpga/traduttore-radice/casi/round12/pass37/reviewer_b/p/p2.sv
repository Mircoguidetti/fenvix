module lzc #(parameter int unsigned WIDTH=2,parameter bit MODE=0,parameter int unsigned CNT_WIDTH=WIDTH==1?1:$clog2(WIDTH))(input logic[WIDTH-1:0] in_i,output logic[CNT_WIDTH-1:0] cnt_o,output logic empty_o);
 localparam int unsigned NumLevels=$clog2(WIDTH); logic[WIDTH-1:0][NumLevels-1:0] index_lut; logic[2**NumLevels-1:0] sel_nodes; logic[2**NumLevels-1:0][NumLevels-1:0] index_nodes; logic[WIDTH-1:0] in_tmp;
 always_comb begin:flip for(int unsigned i=0;i<WIDTH;i++) in_tmp[i]=(MODE)?in_i[WIDTH-1-i]:in_i[i]; end
 for(genvar j=0;unsigned'(j)<WIDTH;j++) assign index_lut[j]=(NumLevels)'(unsigned'(j));
 for(genvar level=0;unsigned'(level)<NumLevels;level++) begin if(unsigned'(level)==NumLevels-1) begin for(genvar k=0;k<2**level;k++) begin
   if(unsigned'(k)*2<WIDTH-1) begin assign sel_nodes[2**level-1+k]=in_tmp[k*2]|in_tmp[k*2+1]; assign index_nodes[2**level-1+k]=(in_tmp[k*2]==1'b1)?index_lut[k*2]:index_lut[k*2+1]; end
   if(unsigned'(k)*2==WIDTH-1) begin assign sel_nodes[2**level-1+k]=in_tmp[k*2]; assign index_nodes[2**level-1+k]=index_lut[k*2]; end
   if(unsigned'(k)*2>WIDTH-1) begin assign sel_nodes[2**level-1+k]=1'b0; assign index_nodes[2**level-1+k]='0; end end end
  else for(genvar l=0;l<2**level;l++) begin assign sel_nodes[2**level-1+l]=sel_nodes[2**(level+1)-1+l*2]|sel_nodes[2**(level+1)-1+l*2+1]; assign index_nodes[2**level-1+l]=(sel_nodes[2**(level+1)-1+l*2]==1'b1)?index_nodes[2**(level+1)-1+l*2]:index_nodes[2**(level+1)-1+l*2+1]; end end
 assign cnt_o=NumLevels>unsigned'(0)?index_nodes[0]:{($clog2(WIDTH)){1'b0}}; assign empty_o=NumLevels>unsigned'(0)?~sel_nodes[0]:~(|in_i);
endmodule
module p2(input [22:0] a,output [4:0] c,d,output e,f,input clk); lzc #(23,1) u(a,c,e); lzc #(.WIDTH(20)) v(a[19:0],d,f); endmodule
