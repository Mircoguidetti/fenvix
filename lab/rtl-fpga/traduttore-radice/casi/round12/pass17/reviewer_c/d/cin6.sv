module t(input signed [7:0] s, output logic y); function automatic logic f(input signed [7:0] x); return x inside {[8'h80:8'hbf]}; endfunction assign y = f(s); endmodule
