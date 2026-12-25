module t(input signed [7:0] s, output logic y); localparam logic [7:0] LO = 8'h80, HI = 8'hbf; always_comb case (s) inside [LO:HI]: y = 1; default: y = 0; endcase endmodule
