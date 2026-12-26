module a8(input clk, rst, input x, output logic [1:0] s, output logic hit);
localparam [1:0] A = 0, B = 1, C = 2; logic [1:0] n; 
always_comb begin n = s; hit = 0; case (s) A: if (x) n = B; B: if (!x) n = C; else n = B; C: begin n = x ? B : A; hit = x; end default: n = A; endcase end
always_ff @(posedge clk, posedge rst) if (rst) s <= A; else s <= n;
endmodule
