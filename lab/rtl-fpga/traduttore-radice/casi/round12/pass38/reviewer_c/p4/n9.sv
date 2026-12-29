module n9(input logic clk, input logic [7:0] d, output logic [7:0] y, output logic [7:0] t);
  logic [7:0] lut [16] = '{8'h01,8'h02,8'h04,8'h08,8'h10,8'h20,8'h40,8'h80,8'h1b,8'h36,8'h6c,8'hd8,8'hab,8'h4d,8'h9a,8'h2f};
  localparam logic [7:0] L [0:3] = '{8'd3, 8'd5, 8'd7, 8'd11}; localparam logic [3:0][7:0] P = {8'd1, 8'd2, 8'd3, 8'd4};
  always_ff @(posedge clk) begin y <= lut[d[3:0]] ^ lut[d[7:4]]; t <= L[d[1:0]] + P[d[3:2]]; end
endmodule
