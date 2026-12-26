module z1(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
typedef enum logic [2:0] {IDLE, RUN, WAIT, DONE} st; st c; logic [7:0] n; 
always_ff @(posedge clk) begin case (c) IDLE: if (a[0]) begin c <= RUN; n <= b; end RUN: if (n == 0) c <= DONE; else begin n <= n - 8'd17; if (a[1]) c <= WAIT; end WAIT: if (!a[1]) c <= RUN; DONE: c <= IDLE; default: c <= st'('x); endcase end
assign q = {5'b0, c}; assign r = n; always_comb priority casez ({c, a[3]}) 4'b0??1: s = 1; 4'b1???: s = 2; default: s = b; endcase
endmodule
