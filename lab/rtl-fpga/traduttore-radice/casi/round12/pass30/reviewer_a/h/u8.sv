module u8(input clk, input signed [7:0] a, input [7:0] b, input signed [3:0] c, output logic [15:0] y, output logic signed [15:0] z, output logic [4:0] w);
  always_ff @(posedge clk) begin y <= a * c + b; z <= a * c; w <= {a < c, a < b, $signed(b) < c, (a >>> c[1:0]) > 4'sd3, (a + b) >>> 1 == 5}; if (a inside {[-5:7], 8'shF0, [8'sd100:$]}) z <= a <<< 3; end
endmodule
