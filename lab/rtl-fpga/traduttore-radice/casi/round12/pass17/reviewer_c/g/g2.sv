module t(input clk, input d, output logic q); logic div, dr; always @(posedge clk) div <= ~div; always @(posedge clk) dr <= d; always @(posedge div) q <= dr; endmodule
