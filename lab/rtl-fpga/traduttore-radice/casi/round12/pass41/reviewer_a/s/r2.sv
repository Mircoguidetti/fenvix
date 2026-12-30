module r2(input logic clk, rst, input logic signed [7:0] x, output logic signed [18:0] y); // fir transposed with symmetric coefs
  localparam logic signed [7:0] C [0:7] = '{8'sd3, -8'sd9, 8'sd27, 8'sd100, 8'sd100, 8'sd27, -8'sd9, 8'sd3}; logic signed [18:0] z [0:7];
  always_ff @(posedge clk) begin z[7] <= rst ? '0 : x * C[7]; for (int i = 0; i < 7; i++) z[i] <= rst ? '0 : z[i+1] + x * C[i]; end assign y = z[0]; endmodule
