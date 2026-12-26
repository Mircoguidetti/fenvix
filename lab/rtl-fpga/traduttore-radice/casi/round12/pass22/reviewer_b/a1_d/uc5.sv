module t(input clk, input [3:0] a, output logic [3:0] y, e);
always_comb begin y=9; (* full_case, parallel_case *) casez (a) 4'b1???: y=1; 4'b?1??: y=2; endcase end
always_comb begin e=9; if (a[3]) e=1; else if (a[2]) e=2;  end
endmodule
