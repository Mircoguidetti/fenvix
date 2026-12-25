module st(input clk, rst_n, go, input [1:0] k, output logic [1:0] s); typedef enum logic [1:0] {A,B,C} t; t c; assign s = c;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= A; else unique case (c) A: if (go) c <= B; B: c <= k[0] ? C : A; C: c <= A; endcase
endmodule
module y3(input clk, rst_n, input [3:0] go, input [1:0] k, output [3:0][1:0] s); for (genvar i=0;i<4;i++) st u(clk, rst_n, go[i], k, s[i]); endmodule
