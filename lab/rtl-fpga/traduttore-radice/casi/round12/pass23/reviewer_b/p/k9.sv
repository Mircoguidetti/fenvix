module m #(parameter int N=2, parameter int W[N]='{default:4})(input [7:0] a, output logic [31:0] o); function automatic int off(int k); off=0; for(int z=0;z<k;z++) off+=W[z]; endfunction for(genvar g=0;g<N;g++) begin:G assign o[off(g)+:W[g]]=a[W[g]-1:0]; end if (off(N)<32) assign o[31:off(N)]='0; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] p,q; m u(a,p); m #(3,'{2,5,7}) v(a,q); assign y={p,q}; assign r={24'd0,a[3:0],a[3:0],18'd0,a[6:0],a[4:0],a[1:0]};

endmodule
