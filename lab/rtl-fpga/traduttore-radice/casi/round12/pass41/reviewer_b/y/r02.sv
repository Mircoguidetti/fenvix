module r02(input logic clk, rst_n, input logic [3:0] a, output logic [7:0] y); logic [7:0] m [4]; logic [1:0] p; always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) begin p <= '0; for (int i=0;i<4;i++) m[i] <= '0; end else begin p <= p + 1'b1; m[p] <= {m[p-1][3:0], a}; m[p+1][7:4] <= '1; end end assign y = m[p-2];
endmodule
