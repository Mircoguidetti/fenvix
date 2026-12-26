module top(input clk, input bit [3:0] p, q, output y, e, output logic l, r);
  for (genvar g = 0; g < 2; g++) begin : x
    logic z;
    always_comb if (p inside {q}) z = 0; else z = 1;
  end
  assign y = x[1].z; assign e = p != q;
  always_latch if (1) begin if (p inside {q}) l = 0; else l = 1; end
  logic [15:0] w; always_ff @(posedge clk) begin if (p inside {q}) w <= 0; else w <= 1; end assign r = w[0];
endmodule
