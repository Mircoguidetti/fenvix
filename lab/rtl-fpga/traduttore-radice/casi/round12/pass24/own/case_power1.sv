module t(output bad); localparam logic [127:0] A0 = 128'd1; case ((+((1'sh1 ** 1) >>> 1))) A0[74:38]: assign bad = 0; default: assign bad = 1; endcase endmodule
