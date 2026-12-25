// a timer used three times; the third one is not used: its inputs are tied
module timer(input clk, input [15:0] f, input [7:0] div, output logic tick);
  logic [15:0] n = 0;
  wire [15:0] lim = f / div + 16'd3;
  always_ff @(posedge clk) if (n >= lim) begin n <= 0; tick <= 1; end else begin n <= n + 1; tick <= 0; end
endmodule
module dz3(input clk, input [15:0] f, input [7:0] d, output [1:0] tick);
  timer u0(.clk(clk), .f(f), .div(d), .tick(tick[0]));
  timer u1(.clk(clk), .f(16'd1000), .div(8'd0), .tick(tick[1]));
endmodule
