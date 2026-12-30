package p; localparam int unsigned PW = 4; typedef logic [PW-1:0] pt; endpackage
module u #(parameter W = 4, type T = logic [3:0], parameter D = 9)(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q[8]); localparam L = W + 1; localparam K = $clog2(D); typedef logic signed [L-2:0] i_t; typedef enum logic [3:0] {A,B} e_t; typedef struct packed {logic [1:0] a; i_t b;} s_t; logic [7:0] m [8];
 always_ff @(posedge clk) begin m[W'(n)] <= d; m[L'(n)] <= d; m[K'(n)] <= d; m[(W-1)'(n)] <= d; m[$clog2(D)'(n)] <= d; m[$bits(d)'(n)] <= d; m[$bits(i_t)'(n)] <= d; m[i_t'(n)] <= d; m[T'(n)] <= d; m[e_t'(n)] <= d; m[s_t'(n)] <= d; m[p::PW'(n)] <= d; m[p::pt'(n)] <= d; m[$clog2(W)'(n)] <= d; m[int'(n)] <= d; m[byte'(n)] <= d; m[{W{1'b1}} & 4'(n)] <= d; end
 assign q = m; endmodule
module t(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q[8], r[8]); u a(clk,n,d,q); u #(.W(3), .T(logic [2:0])) b(clk,n,d,r); endmodule
