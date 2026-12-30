module n15(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 localparam logic [7:0] R [16] = '{0:1, 3:8'h33, 7:8'h77, default:8'hee}; assign q = R[i]; always_ff @(posedge clk) o <= R[a[3:0]] * R[b[3:0]];
endmodule
