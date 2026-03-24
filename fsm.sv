module fsm (
    input  logic       clk,       
    input  logic       rst_n,     
    input  logic [3:0] btn,      
    output logic       led         
);

   
    typedef enum logic [4:0] {
        idle     = 5'b00001,  
        test2    = 5'b00010, 
        test3    = 5'b00100,  
        test4    = 5'b01000, 
        unlocked = 5'b10000   
    } state_t;

    state_t state, next_state;

    logic [3:0] btn_active; 
    logic [3:0] btn_prev;    
    logic [3:0] btn_rise;    

    
    assign btn_active = ~btn;  
    assign btn_rise   = btn_active & ~btn_prev;  

    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            btn_prev <= 4'b0000;  
        else
            btn_prev <= btn_active; 
    end

    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= idle;  
        else
            state <= next_state;  
    end

    
    always_comb begin
        next_state = state;  

        case (state)
            idle: begin
                if (btn_rise[0]) next_state = test2; 
            end
            test2: begin
                if (btn_rise[1]) next_state = test3; 
            end
            test3: begin
                if (btn_rise[1]) next_state = test4;  
            end
            test4: begin
                if (btn_rise[3]) next_state = unlocked;  
            end
            unlocked: begin
                // Stay in unlocked or reset as needed
                // Could transition back to idle, or you can add more conditions here.
            end
            default: next_state = idle;
        endcase
    end

    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            led <= 1'b0;  
        else begin
            case (state)
                idle:     led <= 1'b0;  
                test2:    led <= 1'b1;  
                test3:    led <= 1'b0;  
                test4:    led <= 1'b1;  
                unlocked: led <= 1'b0;  
                default:  led <= 1'b0;  
            endcase
        end
    end

endmodule