
module tf10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:-4] v; logic signed [2:0] i; assign i=b; always_ff @(posedge clk) v[i-:2]<=a; assign y=v; logic [7:0] w; wire [2:0] j=b[2:0]+4; always_ff @(posedge clk) begin w[j]<=a[1]; if(j>0) w[j-3'd1]<=a[0]; end assign e=w; endmodule 
