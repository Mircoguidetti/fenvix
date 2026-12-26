package p; localparam logic [7:0] K=8'hf0; typedef enum logic [3:0] {E2=4'd9,E3} en; typedef struct packed {logic [3:0] h; logic signed [3:0] l;} st; localparam st ST='{h:3,l:-1}; localparam logic [7:0] R[4]='{1,2,3,4}; localparam logic [3:0][7:0] Q[2]='{5,6}; function automatic logic [7:0] f(input [3:0] x); f=x+K; endfunction endpackage
interface qi; localparam logic [3:0] d=3; endinterface
module c #(parameter logic [3:0][7:0] P=8'd5, parameter [9:0] P2=P+1, parameter logic [7:0] A[2]='{0,0})(output [31:0] o); assign o=P^P2^A[0]^A[1]; endmodule
module t #(parameter G=4'd3)(input clk, input [7:0] a, output [31:0] y [2]); typedef logic [7:0] t8_t; typedef struct packed {logic [3:0] h; logic [1:0][1:0] l;} st; typedef enum logic [2:0] {E0,E1,E9} e_t;
localparam logic [3:0] W=p::K>>4; localparam logic [7:0] B=W*20; localparam N=-3; localparam int T[4]='{1,2,3,N}; localparam st S='{h:W,l:B[3:0]}; localparam logic [3:0][7:0] V='{1,2,W,B}; localparam st [1:0] U={S,S};
function automatic [15:0] f(input int n); f=1; for (int k=0;k<n;k++) f=f*3+W; endfunction
for (genvar i=0;i<2;i++) begin : g localparam logic [15:0] W=i+20; if (("AB" ? V[1] : '1)) begin c #(.P(st'(B)),.P2((p::R[2] << st'(B))),.A('{default:(W < $unsigned(N))})) u(y[i]); end else begin c #(1'b1) u(y[i]); defparam u.P2=G; end end endmodule
