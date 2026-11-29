local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local e = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef

local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Primitives = ReplicatedStorage.Shared.ReactComponents.ui
local VStack = require(Primitives.VStack)
local SmallButton = require(Primitives.SmallButton)
local SmallText = require(Primitives.SmallText)
local Toasts = require(script.Parent.Toasts)

local ReportPanel = function(props)
	local panel, setPanel = useState("none")
	local targetId, setTargetId = useState(nil)
	local submitting, setSubmitting = useState(false)
	local submittingRef = useRef(false)
	local toast = Toasts.useToast()

	useEffect(function()
		local unsub = UIState:subscribe(function(state)
			setPanel(state.panel)
			setTargetId(state.reportTargetId)
		end)
		setPanel(UIState:getState().panel)
		setTargetId(UIState:getState().reportTargetId)
		return unsub
	end, {})

	if panel ~= "reportMenu" or not targetId then
		return nil
	end

	local submitReport = function()
		if submittingRef.current then
			return
		end

		local state = UIState:getState()
		local reportTarget = if state.panel == "reportMenu" then state.reportTargetId else nil
		if type(reportTarget) ~= "string" or reportTarget == "" then
			return
		end

		submittingRef.current = true
		setSubmitting(true)

		task.spawn(function()
			local ok, success, message = pcall(function()
				return Remotes.SubmitReport:InvokeServer(reportTarget, "Inappropriate Build", "Submitted via Mailbox")
			end)

			submittingRef.current = false
			setSubmitting(false)

			local succeeded = ok and success == true
			local responseMessage = if type(message) == "string" and message ~= "" then message else nil

			if toast then
				if succeeded then
					toast.open(responseMessage or "Report submitted.", 3, Color3.fromRGB(120, 220, 150))
				else
					toast.open(responseMessage or "Report failed. Try again.", 3, Color3.fromRGB(255, 90, 90))
				end
			end

			if not succeeded then
				return
			end

			local currentState = UIState:getState()
			if currentState.panel == "reportMenu" and currentState.reportTargetId == reportTarget then
				UIState.setReportTargetId(nil)
				UIState.toggle("none")
			end
		end)
	end

	return e("Frame", {
		Size = UDim2.new(0, 300, 0, 200),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(40, 40, 40),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		Layout = e(VStack, {
			Padding = { All = UDim.new(0, 16) },
			Spacing = UDim.new(0, 12),
			AutomaticSize = Enum.AutomaticSize.Y,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalFlex = "Fill",
		}, {
			Title = e(SmallText, {
				Text = "Report Plot",
				LayoutOrder = 1,
				TextSize = 24,
				TextColor3 = Color3.new(1, 0.2, 0.2),
			}),
			Desc = e(SmallText, {
				Text = "Does this plot contain inappropriate content? ",
				LayoutOrder = 2,
				TextWrapped = true,
				Size = UDim2.new(1, 0, 0, 60),
			}),
			SubmitBtn = e(SmallButton, {
				Text = submitting and "Sending..." or "Submit Report",
				LayoutOrder = 3,
				BackgroundColor3 = Color3.new(0.8, 0.2, 0.2),
				[React.Event.Activated] = submitReport,
			}),
			CancelBtn = e(SmallButton, {
				Text = "Cancel",
				LayoutOrder = 4,
				BackgroundColor3 = Color3.new(0.5, 0.5, 0.5),
				[React.Event.Activated] = function()
					UIState.setReportTargetId(nil)
					UIState.toggle("none")
				end,
			}),
		}),
	})
end

return ReportPanel
