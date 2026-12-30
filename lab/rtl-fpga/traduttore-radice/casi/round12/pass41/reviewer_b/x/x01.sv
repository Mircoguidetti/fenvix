module x01(input logic clk, input logic [3:0] a, output logic [7:0] y); logic [7:0] t; always_ff @(posedge clk) begin unique0 if (a[0]) t <= 1; else if (a[1]) t <= 2; priority case (1'b1) a[2]: y <= t; a[3]: y <= ~t; default: y <= '1; endcase end
endmodule
