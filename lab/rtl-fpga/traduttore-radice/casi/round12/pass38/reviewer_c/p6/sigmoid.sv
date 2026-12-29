module sigmoid(input logic clk, input logic signed [15:0] x, output logic [15:0] y, output logic signed [15:0] g);
  localparam int N = 8; localparam logic signed [15:0] SL [N] = '{16'sd1021,16'sd900,16'sd720,16'sd520,16'sd340,16'sd200,16'sd110,16'sd60}; localparam logic signed [15:0] IC [0:N-1] = '{16'sd2048,16'sd2169,16'sd2529,16'sd3129,16'sd3849,16'sd4549,16'sd5089,16'sd5439};
  logic [15:0] ax; logic [2:0] s; logic signed [31:0] p; logic signed [15:0] t; assign ax = x[15] ? 16'(-x) : x; assign s = ax >= 16'h2000 ? 3'd7 : ax[12:10]; assign p = $signed({1'b0, ax[14:0]}) * SL[s]; assign t = 16'((p >>> 12) + IC[s]);
  always_ff @(posedge clk) begin y <= x[15] ? 16'd4096 - t : t; g <= 16'((32'(t) * (32'sd4096 - t)) >>> 12); end
endmodule
