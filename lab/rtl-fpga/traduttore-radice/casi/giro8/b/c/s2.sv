module s2(input clk, input signed [7:0] e, f, input [7:0] d, input [2:0] i, input a, output reg [31:0] q0);
  integer n; int m; byte by; shortint sh; reg signed [7:0] arr [0:3]; logic signed [1:0][7:0] pk; time tt;
  localparam signed [7:0] LP [0:1] = '{-8'sd4, 8'sd5};
  always @(posedge clk) begin n <= e; m <= e; by <= d; sh <= {d, e}; arr[i[1:0]] <= e; end
  always @(posedge clk) begin
    q0[0] <= n[7:0] > e; q0[1] <= m[7:0] > e; q0[2] <= by[3:0] > e; q0[3] <= sh[15:8] > sh[7:0]; q0[4] <= arr[i[1:0]] > e; q0[5] <= arr[i[1:0]][3:0] > e; q0[6] <= by[7] > e;
    q0[7] <= n > e; q0[8] <= by > e; q0[9] <= sh > e; q0[10] <= n[31:24] > m[7:0]; q0[11] <= LP[i[0]] > e; q0[12] <= LP[0][3:0] > e; q0[13] <= by[7:4] > by[3:0]; q0[14] <= n[i +: 4] > m[7:4]; q0[15] <= sh[i +: 4] > by[3:0];
    q0[16] <= by[i] > n[0];
    q0[31:17] <= 0;
  end
endmodule
