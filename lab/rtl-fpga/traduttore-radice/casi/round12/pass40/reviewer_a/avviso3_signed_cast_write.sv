module n1(input logic signed [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m >= 0 && m <= 4) x[$signed(3'(m))] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module n2(input logic signed [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m >= 0 && m <= 4) x[3'(m)] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module n3(input logic signed [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m >= 0 && m <= 4) x[$signed(m[2:0])] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module n4(input logic [2:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m <= 4) x[$signed(m)] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module n5(input logic signed [2:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; x[m] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module n6(input logic signed [3:0] m, output logic [7:0] y); logic x[8]; always_comb begin x = '{default:0}; if (m >= 0) x[3'(m)] = 1; end assign y = {x[7],x[6],x[5],x[4],x[3],x[2],x[1],x[0]}; endmodule
