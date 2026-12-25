module t(input clk, input [5:0] n, output logic [63:0] y); localparam logic [63:0] B=64'd2; assign y=B**n; endmodule
