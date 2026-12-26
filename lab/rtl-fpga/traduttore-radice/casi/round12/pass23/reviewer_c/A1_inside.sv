module sat(input clk, input valid, input signed [15:0] acc, output logic signed [7:0] q, output logic ok);
  always_ff @(posedge clk)
    if (valid && (acc inside {[-128:127]})) begin q <= acc[7:0]; ok <= 1; end
    else begin q <= 0; ok <= 0; end
endmodule
module sat2(input signed [15:0] acc, output logic ok, good);
  always_comb if (acc inside {[-128:127]}) ok = 1; else ok = 0;
  assign good = acc >= -128 && acc <= 127;
endmodule
