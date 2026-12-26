module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[2][3]; always_comb begin foreach(m[p,q]) m[p][q]=a+p*8+q; y=0; foreach(m[p,q]) y=y*3+m[p][q]; r=0; for(int p=0;p<2;p++) for(int q=0;q<3;q++) r=r*3+8'(a+p*8+q); end

endmodule
