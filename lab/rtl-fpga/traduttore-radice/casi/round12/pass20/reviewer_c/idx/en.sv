
module t_en(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); typedef enum logic [3:0] {A=1,B=9} e; e x; assign x = d[0] ? A : B; logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) m[x] <= d; endmodule
