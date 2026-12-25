module t_3(input clk, input [7:0] a, output logic [7:0] o); localparam Z = 1'bz; always_ff @(posedge clk) if (a[0] === Z) o <= 1; else o <= 2; endmodule
