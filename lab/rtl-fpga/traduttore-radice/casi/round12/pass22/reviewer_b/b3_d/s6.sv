module t(input clk, input [7:0] a, output logic [7:0] y,y1, output [7:0] w);
logic [7:0] q='h5a; wire [7:0] z=q+1; always_ff @(posedge clk) q<=z; assign y=q; logic [7:0] c=8'd1; always_comb y1=c+a; const logic [7:0] k=8'd9; assign w=c^8'd9;
endmodule
