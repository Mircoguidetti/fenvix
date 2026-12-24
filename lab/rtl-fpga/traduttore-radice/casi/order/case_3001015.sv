module case_3001015(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [3:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = (d + 6'd0);
  reg a2 = 0; 
  reg [5:0] ram6 [0:7]; wire [2:0] ram6_a = (e - 6'd0); wire [2:0] ram6_b = e; wire [5:0] ram6_d = (a2 ? e : d); wire [5:0] ram6_e = (d - t1); reg [5:0] rd7;
  integer ram6_ib; always @(posedge clk) begin if ((en ^ (~a2))) for (ram6_ib = 0; ram6_ib < 3; ram6_ib = ram6_ib + 1) if (t1[ram6_ib]) ram6[ram6_b][ram6_ib * 2 +: 2] <= ram6_e[ram6_ib * 2 +: 2]; end
endmodule
