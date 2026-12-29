module t #(parameter N=8)(input clk, rst, we, inv, input [2:0] wa, input [11:0] key, input [11:0] wk, output logic hit, output logic [2:0] idx, output logic multi);
 logic [11:0] tag [N]; logic [N-1:0] v, m; genvar g; generate for (g=0; g<N; g=g+1) begin: c assign m[g] = v[g] && tag[g] ==? {key[11:4], key[3:0]}; end endgenerate
 always @(posedge clk) begin if (we) tag[wa] <= wk; if (rst) v <= 0; else begin if (inv) v[wa] <= 0; if (we) v[wa] <= 1; end end
 always_comb begin hit = |m; multi = $countones(m) > 1; idx = 0; casez (m) 8'b???????1: idx = 0; 8'b??????10: idx = 1; 8'b?????100: idx = 2; 8'b????1000: idx = 3; 8'b???10000: idx = 4; 8'b??100000: idx = 5; 8'b?1000000: idx = 6; 8'b10000000: idx = 7; endcase end
endmodule
