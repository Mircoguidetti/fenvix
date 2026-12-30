module s34(input clk, rst, push, pop, input [31:0] d, output logic [31:0] q, output logic ov); // srl fifo
 logic [31:0] s [15:0]; logic [4:0] n; always_ff @(posedge clk) begin if (push) begin s[0] <= d; s[15:1] <= s[14:0]; end if (rst) n <= '0; else n <= n + push - pop; end assign q = s[n[3:0] - 1'b1]; assign ov = n > 16; endmodule
