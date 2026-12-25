module dfs #(parameter P = 1)(output [31:0] w, output [63:0] v); assign w = $bits(P); assign v = {8'hA5, P}; endmodule
module dfx #(parameter P = 4'd3+4'd9)(output [31:0] w); localparam L = 4'd3 + 4'd9; localparam M = '1; localparam N = P; assign w = $bits(P)*1000000+$bits(L)*10000+$bits(M)*100+$bits(N); endmodule
module df #(parameter [7:0] T = 8'h3)(input clk, input a, output [31:0] w1,w2,w3,w4,w5,w6,w7,w8,w9, output [63:0] v1,v2,v3,v4,v5,v6,v7,v8);
  localparam logic [7:0] Q = 8'h12; localparam signed [3:0] S = -1; typedef enum logic [2:0] {E0,E1,E2} en;
  dfs #(.P(Q)) u1(w1,v1); dfs #(.P(T)) u2(w2,v2); dfs #(.P(Q+8'd1)) u3(w3,v3); dfs #(.P(E2)) u4(w4,v4);
  dfs #(.P({Q,Q})) u5(w5,v5); dfs #(.P(Q[3:0])) u6(w6,v6); dfs #(.P(S)) u7(w7,v7); dfs #(.P(8'(5))) u8(w8,v8); dfx u9(w9);
endmodule
