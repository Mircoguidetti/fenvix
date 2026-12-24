module t(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] r [2]; assign z = r[0]; always_ff @(posedge clk) r[1] <= a;
 always_ff @(posedge clk) begin logic [4:0] i; i = 0; while (i != {1'b0, r[0][3:0]} ) begin i = i + 5'd1; r[0][3:0] <= r[0][3:0] + 4'd1; end if (i == 0) r[0] <= a; y <= i; end
endmodule
