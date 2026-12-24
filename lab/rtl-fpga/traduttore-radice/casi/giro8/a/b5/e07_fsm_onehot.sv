module e07_fsm_onehot(input clk, input rst_n, input a, input b, output reg o); localparam I = 0, R = 1, D = 2; reg [2:0] s, n; always @(posedge clk or negedge rst_n) if (!rst_n) s <= 3'b001; else s <= n;
always @* begin n = 3'b000; case (1'b1) s[I]: if (a) n[R] = 1'b1; else n[I] = 1'b1; s[R]: if (b) n[D] = 1'b1; else n[R] = 1'b1; s[D]: n[I] = 1'b1; endcase end always @(posedge clk) o <= s[D];
endmodule
