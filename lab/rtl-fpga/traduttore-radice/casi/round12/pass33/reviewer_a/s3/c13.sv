module t(input clk, output logic [15:0] y); wire [15:0] w; for (genvar i=0;i<4;i++) assign w[4*i+:4] = i*3; initial y = w; always_ff @(posedge clk) y <= {y[14:0], y[15]}; endmodule
