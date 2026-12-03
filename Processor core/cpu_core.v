`timescale 1ns / 1ps

module cpu_core #(parameter PROGRAM = 1) (
    input clk,
    input rst,
    input [7:0] ip,
    output reg  [7:0] op
);

    // states
    localparam FETCH   = 3'd0,
               EXECUTE = 3'd1,
               STIND   = 3'd2,
               LDIND1  = 3'd3,
               LDIND2  = 3'd4,
               EXIT    = 3'd5;

    // registers
    reg [7:0] pc;
    reg [7:0] acc;
    reg c;            // carry / borrow
    reg [2:0] state;
    reg [2:0] func;         // ALU function for the EXECUTE cycle
    reg en_acc;       // "write the ALU result into acc" (next cycle) f i n
    reg en_pc;        // "take the branch" (next cycle) br

    wire halted = (state == EXIT);   // handy for the testbench

    // memory
    reg  [8:0] r_addr;
    wire [7:0] r_data;
    reg  w_en;
    reg  [8:0] w_addr;
    reg  [7:0] w_data;

    lipsi_mem #(.PROGRAM(PROGRAM)) Memory (
        .clk(clk),
        .r_addr(r_addr),
        .r_data(r_data),
        .w_en(w_en),
        .w_addr(w_addr),
        .w_data(w_data)
    );

    // ALU (9 bit: bit 8 = carry / borrow)
    function [8:0] alu_eval;
        input [2:0] fn;
        input [7:0] a;
        input [7:0] b;
        input cin;
        
        begin
            case (fn)
                3'b000: alu_eval = {1'b0, a} + {1'b0, b}; // add
                3'b001: alu_eval = {1'b0, a} - {1'b0, b}; // sub
                3'b010: alu_eval = {1'b0, a} + {1'b0, b} + cin; // adc
                3'b011: alu_eval = {1'b0, a} - {1'b0, b} - cin; // sbb
                3'b100: alu_eval = {1'b0, a & b}; //bitwise and  
                3'b101: alu_eval = {1'b0, a | b}; //bitwise or
                3'b110: alu_eval = {1'b0, a ^ b}; //bitwise xor  
                default: alu_eval = {1'b0, b};  //load // ld
            endcase
        end
    endfunction

    wire [8:0] alu_res = alu_eval(func, acc, r_data, c);

    // branch decision (looks at the branch instruction sitting in r_data)
    wire acc_zero  = (acc == 8'h00);
    wire branch = (r_data[1:0] == 2'b00) || 
                     (r_data[1:0] == 2'b10 &&  acc_zero) ||
                     (r_data[1:0] == 2'b11 && !acc_zero);

    // combinational: what to ask the memory
    reg [7:0] next_pc;
    reg upd_pc; //update PC

    always @(*) begin
        // defaults: read the next instruction byte, move pc forward
        w_en   = 1'b0;
        w_addr = {1'b1, r_data};       // data half, address = value just read
        w_data = acc;
        upd_pc  = 1'b1;
        next_pc = en_pc ? r_data : (pc + 8'd1); //en_pc = enable pc load
        r_addr = {1'b0, next_pc}; //read from rom instructions

        //from RAM
        case (state)
            FETCH: begin
                if (r_data[7] == 1'b0) begin
                    // ALU with register: read the register, keep pc
                    upd_pc  = 1'b0;
                    r_addr = {5'b10000, r_data[3:0]}; //only 16 registers store data in RAM 
                end
                
                else begin
                    case (r_data[7:4])
                        4'h8: begin                         // st rx
                            w_en   = 1'b1;
                            w_addr = {5'b10000, r_data[3:0]};
                        end
                        
                        4'h9: begin                         // brl rx
                            w_en   = 1'b1;
                            w_addr = {5'b10000, r_data[3:0]};
                            w_data = pc + 8'd1;            // return address => not pc but pc+1 , becuase of the next address that we will be reading from
                            next_pc = acc;                  // jump to A
                            r_addr = {1'b0, acc};
                        end
                        
                        4'hA: begin                         // ldind: read register
                            upd_pc  = 1'b0;
                            r_addr = {5'b10000, r_data[3:0]};
                        end
                        
                        4'hB: begin                         // stind: read register
                            upd_pc  = 1'b0;
                            r_addr = {5'b10000, r_data[3:0]};
                        end
                        
                        default: ;                          // C, D, E, F: defaults
                    endcase
                end
            end

            STIND: begin
                w_en = 1'b1;       // mem[{1, pointer}] = acc
            end

            LDIND1: begin
                upd_pc  = 1'b0;
                r_addr = {1'b1, r_data};   // read the data the pointer points to
            end

            EXIT: begin
                upd_pc = 1'b0;
            end

            default: ;              // EXECUTE, LDIND2: defaults
        endcase

        // while in reset, point the memory at address 0 so the first
        // instruction is ready when the CPU starts
        if (rst)
            r_addr = 9'd0;
    end

    // ---------------- sequential ----------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc     <= 8'h00;
            acc    <= 8'h00;
            c      <= 1'b0;
            op <= 8'h00;
            state  <= FETCH;
            func   <= 3'd0;
            en_acc <= 1'b0;
            en_pc  <= 1'b0;
        end
        else begin
            en_acc <= 1'b0;
            en_pc  <= 1'b0;

            if (upd_pc)
                pc <= next_pc;

            // finish an ALU / ldind operation (decided one cycle earlier)
            if (en_acc) begin
                acc <= alu_res[7:0];
                if (!func[2])               // carry only for add/sub/adc/sbb
                    c <= alu_res[8];
            end

            case (state)
                FETCH: begin
                    func <= r_data[6:4];
                    if (r_data[7] == 1'b0) begin           // ALU register
                        en_acc <= 1'b1;
                        state  <= EXECUTE;
                    end
                    else begin
                        case (r_data[7:4])
                            4'hA: state <= LDIND1;
                            4'hB: state <= STIND;
                            4'hC: begin                     // ALU immediate
                                func   <= r_data[2:0];
                                en_acc <= 1'b1;
                                state  <= EXECUTE;
                            end
                            4'hD: begin                     // branch
                                en_pc <= branch;
                                state <= EXECUTE;
                            end
                            4'hE: begin                     // shift (my own encoding)
                                case (r_data[1:0])
                                    2'b00: acc <= {acc[6:0], 1'b0};   // shift left
                                    2'b01: acc <= {1'b0, acc[7:1]};   // shift right
                                    default: ;
                                endcase
                            end
                            4'hF: begin
                                if (r_data == 8'hFF)
                                    state <= EXIT;
                                else begin                  // io: out = A, A = in
                                    op <= acc;
                                    acc    <= ip;
                                end
                            end
                            default: ;                      // 8 (st), 9 (brl): 1 cycle
                        endcase
                    end
                end

                EXECUTE: state <= FETCH;
                STIND:   state <= FETCH;

                LDIND1: begin
                    func   <= 3'd7;         // "ld"
                    en_acc <= 1'b1;
                    state  <= LDIND2;
                end

                LDIND2:  state <= FETCH;
                EXIT:    state <= EXIT;
                default: state <= FETCH;
            endcase
        end
    end

endmodule
