module fb2(input clk, input [2:0] s, input [31:0] a, output logic [31:0] y, output logic [3:0] q);
 enum logic [2:0] {IDLE=1, RUN=3, X=6} st = IDLE; always_ff @(posedge clk) begin unique0 if (s == 1) st <= RUN; else if (s == 2) st <= X; else if (s[2]) st <= IDLE; q <= st + st.num(); end
 always_comb begin y = 'x; priority case (1'b1) s[0]: y = a; s[1]: y = ~a; default: y = 32'(signed'(a[7:0])); endcase end
endmodule
