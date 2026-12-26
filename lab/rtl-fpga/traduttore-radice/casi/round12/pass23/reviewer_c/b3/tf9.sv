
module tf9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] m[-2:1]; always_ff @(posedge clk) m[$signed(a[1:0])]<=b; logic signed [1:0] i; assign i=b; assign y=m[i]; logic [3:0] n[4]; always_ff @(posedge clk) n[a[1:0]]<=b; assign e=n[b[1:0]]; endmodule 
