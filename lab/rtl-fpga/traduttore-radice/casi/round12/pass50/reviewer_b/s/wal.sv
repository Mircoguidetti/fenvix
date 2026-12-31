// multiplier: partial products (Booth), reduced by rows of carry save adders kept in an array of arrays
module wal #(parameter W=SIZE, R=W/2+1)(input logic clk, input logic signed [W-1:0] a, b, output logic signed [2*W-1:0] p);
  function automatic int left(input int n, s); for (int i = 0; i < s; i++) n = n - n/3; return n; endfunction
  localparam S = 12; logic [2*W-1:0] t [S+1][R]; 
  for (genvar i = 0; i < R; i++) begin : pp wire [2:0] c = i == 0 ? {b[1:0], 1'b0} : 3'(({{4{b[W-1]}}, b}) >> (2*i-1)); wire signed [W+1:0] m = c == 3'd3 ? {a[W-1], a, 1'b0} : c == 3'd4 ? -{a[W-1], a, 1'b0} : c inside {3'd1, 3'd2} ? {{2{a[W-1]}}, a} : c inside {3'd5, 3'd6} ? -{{2{a[W-1]}}, a} : '0; assign t[0][i] = {{(W-2){m[W+1]}}, m} << (2*i); end
  for (genvar s = 0; s < S; s++) begin : st localparam N = left(R, s); for (genvar i = 0; i < R; i++) begin : x
    if (i < N/3) begin assign t[s+1][2*i] = t[s][3*i] ^ t[s][3*i+1] ^ t[s][3*i+2]; assign t[s+1][2*i+1] = {(t[s][3*i] & t[s][3*i+1]) | (t[s][3*i+2] & (t[s][3*i] ^ t[s][3*i+1])), 1'b0}; end
    if (i < N%3) assign t[s+1][N/3*2+i] = t[s][N/3*3+i]; if (i >= left(R, s+1)) assign t[s+1][i] = '0; end end
  always_ff @(posedge clk) p <= t[S][0] + t[S][1];
endmodule
