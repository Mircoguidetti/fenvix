module t(input clk, input signed [3:0] n, input d, output logic [15:0] y); logic [7:-8] w; always @(posedge clk) begin w[n -: 2] <= {d, ~d}; end assign y = w; endmodule
