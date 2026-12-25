module t(input signed [7:0] s, output logic y); generate for (genvar i = 0; i < 1; i++) begin if (1) assign y = |{s inside {[8'h80:8'hbf]}}; end endgenerate endmodule
