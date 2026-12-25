// top=t
module lzc #(parameter int WIDTH=8, localparam int CW=$clog2(WIDTH))(input logic [WIDTH-1:0] in_i, output logic [CW-1:0] cnt_o, output logic empty_o); // the style of common_cells
 localparam int NL=$clog2(WIDTH); logic [WIDTH-1:0][NL-1:0] index_lut; logic [2**NL-1:0] sel_nodes; logic [2**NL-1:0][NL-1:0] index_nodes; for (genvar j=0;j<WIDTH;j++) assign index_lut[j]=NL'(j);
 for (genvar level=0;level<NL;level++) begin : gl if (level==NL-1) begin for (genvar k=0;k<2**level;k++) begin assign sel_nodes[2**level-1+k]=in_i[k*2]|in_i[k*2+1]; assign index_nodes[2**level-1+k]=in_i[k*2]?index_lut[k*2]:index_lut[k*2+1]; end end else for (genvar l=0;l<2**level;l++) begin assign sel_nodes[2**level-1+l]=sel_nodes[2**(level+1)-1+l*2]|sel_nodes[2**(level+1)-1+l*2+1]; assign index_nodes[2**level-1+l]=sel_nodes[2**(level+1)-1+l*2]?index_nodes[2**(level+1)-1+l*2]:index_nodes[2**(level+1)-1+l*2+1]; end end
 assign sel_nodes[2**NL-1]=0; assign index_nodes[2**NL-1]='0; assign cnt_o=index_nodes[0]; assign empty_o=~sel_nodes[0]; endmodule
module t(input logic clk, rst_n, input logic [7:0] req, input logic [7:0][15:0] d, output logic [15:0] o, output logic v); logic [2:0] c; logic e; lzc #(8) u(req,c,e);
 function automatic logic [15:0] swap(input logic [15:0] x); return {x[7:0],x[15:8]}; endfunction
 logic [15:0] n; always_comb begin n='0; if (!e) begin n=swap(d[c]); end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o<='0; v<=0; end else begin o<=n; v<=!e; end endmodule
