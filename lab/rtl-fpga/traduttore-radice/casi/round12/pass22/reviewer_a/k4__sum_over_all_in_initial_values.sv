// sum over all in initial values of a reg
module t(input clk, input [7:0] a, output logic [31:0] g, h); localparam logic [7:0] SIZE [2] = '{8'd200, 8'd80}; initial begin g = SIZE.sum(); h = 24; end always_ff @(posedge clk) begin g <= g; h <= h; end endmodule
