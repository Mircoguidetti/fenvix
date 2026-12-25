module pp11(input clk, input [7:0] a, output logic [7:0] y); localparam N = 3; wire [2:0] t = N; logic [7:0] c; always @(posedge t[1]) c <= 3; always @(posedge t[2]) c <= 5; assign y = c; endmodule
