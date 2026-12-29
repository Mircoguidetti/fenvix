module q1 #(parameter type DT=logic signed [7:0],parameter int N=$bits(DT),parameter int TAB[3]='{5,-3,7},parameter logic [3:0][7:0] PK={8'd1,8'd2,8'd3,8'd4})(input clk,rst,input DT x,y,output DT z,output logic [31:0] k,output logic [N-1:0] g);
 localparam type W=logic signed [2*N-1:0]; W p; type(p) p2; let mx(a,b)=((a)>(b)?(a):(b)); initial begin if(N<4) $error("bad"); end
 always_ff @(posedge clk) if(rst) begin p<='0; p2<='0; end else begin p<=W'(x)*W'(y)+TAB[1]; p2<=p+TAB[x[0]+x[1]]; end
 assign z=DT'(mx(p2>>>4,W'(-5))); assign k=32'(PK[y[1:0]])+$left(p)+$size(PK)+$high(TAB)+$clog2(N*3)+$unsigned(TAB[1]); for(genvar i=0;i<N;i++) begin if(i%2) assign g[i]=x[i]^y[N-1-i]; else assign g[i]=&x[i:0]; end
 a1: assert property(@(posedge clk) disable iff(rst) x==x); c1: cover property(@(posedge clk) x>y);
 always_comb assert(z>=-128) else $error("no");
endmodule
