module sigm #(parameter int N=64) (input logic clk, input logic signed [15:0] x, output logic [15:0] y, output logic [7:0] g);
  function automatic logic [15:0] f(int i); int v; v = 0; for (int k=0;k<8;k++) v += (i*i*(k+3)) >> k; return 16'(v ^ (i<<5)); endfunction
  logic [15:0] rom [N]; initial for (int i=0;i<N;i++) rom[i] = f(i);
  localparam logic [7:0] T [0:15] = '{8'd1,8'd3,8'd7,8'd12,8'd20,8'd33,8'd54,8'd88,8'd143,8'd200,8'd211,8'd222,8'd233,8'd244,8'd250,8'd255};
  logic [15:0] a,b; logic [5:0] fr; wire [15:0] ax = x[15] ? -x : x; wire [5:0] i0 = ax[14:9]; 
  always_ff @(posedge clk) begin a <= rom[i0]; b <= rom[i0 == N-1 ? i0 : i0+6'd1]; fr <= ax[8:3]; g <= T[x[3:0]] + T[~x[3:0]]; end
  assign y = a + 16'(($signed({1'b0,b}) - $signed({1'b0,a})) * $signed({1'b0,fr}) >>> 6);
endmodule
