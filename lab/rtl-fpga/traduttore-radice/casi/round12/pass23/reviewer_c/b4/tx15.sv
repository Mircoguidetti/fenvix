module q15 #(parameter W=8, parameter [W-1:0] R={W{1'b0}})(input clk,en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge clk) if(en) q<=R; else q<=d; endmodule
module tx15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; q15 #(16,16'hbeef) u(clk,en,a,o); assign y=o; logic [15:0] r; always_ff @(posedge clk) r<=en?16'hbeef:a; assign e=r; endmodule 
