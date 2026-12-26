module g_mixed_ev(input clk, input signed [7:0] s, input [7:0] a, output logic [7:0] q, w); localparam W = 1;
always @(posedge (s inside {8'd200, 8'd100})) q <= q + 1;
always @(posedge ((8'(s) == 200 || s == 100))) w <= w + 1;
endmodule
