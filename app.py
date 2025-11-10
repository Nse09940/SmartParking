import sys

sys.path.insert(0, 'ml/')
import streamlit as st
import pandas as pd
import numpy as np
import plotly.graph_objects as go
import plotly.express as px
from predict import load_model_and_scaler

st.set_page_config(page_title="SmartParking ML Analytics", page_icon="📊", layout="wide")


@st.cache_resource
def load_model_data():
    model, scaler = load_model_and_scaler('ml/custom_model_weights.json', 'ml/custom_scaler_params.json')
    df = pd.read_csv('data/SmartParking_Preprocessed.csv')
    df['DateTime'] = pd.to_datetime(df['DateTime'])
    return model, scaler, df


model, scaler, df = load_model_data()

st.title("📊 SmartParking ML - Аналитика и валидация модели")
st.markdown("---")

# Вкладки
tab1, tab2, tab3 = st.tabs(["🎯 Валидация", "📈 Графики производительности", "📉 Анализ ошибок"])

with tab1:
    st.header("Сравнение: Реальность vs Прогноз")

    num_examples = st.sidebar.slider("Количество примеров:", 1, 20, 5)
    random_seed = st.sidebar.number_input("Random seed:", 0, 1000, 42)

    if st.sidebar.button("🔄 Новые примеры"):
        st.rerun()

    np.random.seed(random_seed)
    test_indices = np.random.choice(len(df), size=num_examples, replace=False)

    day_names = ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье']

    all_errors = []
    all_real = []
    all_pred = []

    for i, idx in enumerate(test_indices):
        row = df.iloc[idx]

        real_occupancy = row['Occupancy_Rate']

        features = [
            row['Hour'], row['DayOfWeek'], row['Month'], row['DayOfMonth'],
            row['Quarter'], row['IsWeekend'], row['Vehicle_Count'],
            row['Avg_Traffic_Level'], row['Avg_Weather_Temp'],
            row['Weather_Precipitation'], row['Avg_Parking_Duration'],
            row['EV_Percentage'], row['Zone_A_Pct'], row['Zone_B_Pct'],
            row['Zone_C_Pct'], row['Zone_D_Pct'], row['Occupancy_Lag_1h'],
            row['Occupancy_Lag_2h'], row['Occupancy_Lag_3h'],
            row['Occupancy_Lag_6h'], row['Occupancy_Lag_12h'],
            row['Occupancy_Lag_24h'], row['Occupancy_MA_3h'],
            row['Occupancy_MA_6h'], row['Occupancy_MA_12h'],
            row['Occupancy_MA_24h']
        ]

        X = np.array([features], dtype=np.float64)
        X_scaled = scaler.transform(X)

        probs = model.predict_proba(X_scaled)[0]
        pred_occupancy = probs[0] * 0.15 + probs[1] * 0.50 + probs[2] * 0.85

        all_errors.append(abs(pred_occupancy - real_occupancy))
        all_real.append(real_occupancy)
        all_pred.append(pred_occupancy)

        datetime_str = row['DateTime'].strftime('%Y-%m-%d %H:%M')
        day_name = day_names[int(row['DayOfWeek'])]

        st.markdown(f"### Пример {i + 1}: {datetime_str} ({day_name})")

        col1, col2, col3 = st.columns([1, 1, 1])

        with col1:
            st.metric("🎯 Реально", f"{int(real_occupancy * 100)}%")
            st.progress(real_occupancy)

        with col2:
            st.metric("🤖 Прогноз", f"{int(pred_occupancy * 100)}%")
            st.progress(pred_occupancy)

        with col3:
            error = abs(pred_occupancy - real_occupancy) * 100
            error_color = "🟢" if error < 10 else "🟡" if error < 20 else "🔴"
            st.metric(f"{error_color} Ошибка", f"{error:.1f}%")

        st.markdown("---")

    # Сводная статистика
    st.markdown("## 📊 Сводная статистика по выборке")

    col1, col2, col3, col4 = st.columns(4)

    with col1:
        st.metric("Средняя ошибка", f"{np.mean(all_errors) * 100:.1f}%")

    with col2:
        st.metric("Медианная ошибка", f"{np.median(all_errors) * 100:.1f}%")

    with col3:
        st.metric("Мин. ошибка", f"{np.min(all_errors) * 100:.1f}%")

    with col4:
        st.metric("Макс. ошибка", f"{np.max(all_errors) * 100:.1f}%")

with tab2:
    st.header("📈 Графики производительности модели")

    # Тестируем на большей выборке
    n_test = st.slider("Размер тестовой выборки:", 50, 500, 100)

    if st.button("🔬 Запустить полный тест"):
        with st.spinner('Тестирование модели...'):
            np.random.seed(42)
            test_idx = np.random.choice(len(df), size=n_test, replace=False)

            test_real = []
            test_pred = []
            test_errors = []

            for idx in test_idx:
                row = df.iloc[idx]
                real_occ = row['Occupancy_Rate']

                features = [
                    row['Hour'], row['DayOfWeek'], row['Month'], row['DayOfMonth'],
                    row['Quarter'], row['IsWeekend'], row['Vehicle_Count'],
                    row['Avg_Traffic_Level'], row['Avg_Weather_Temp'],
                    row['Weather_Precipitation'], row['Avg_Parking_Duration'],
                    row['EV_Percentage'], row['Zone_A_Pct'], row['Zone_B_Pct'],
                    row['Zone_C_Pct'], row['Zone_D_Pct'], row['Occupancy_Lag_1h'],
                    row['Occupancy_Lag_2h'], row['Occupancy_Lag_3h'],
                    row['Occupancy_Lag_6h'], row['Occupancy_Lag_12h'],
                    row['Occupancy_Lag_24h'], row['Occupancy_MA_3h'],
                    row['Occupancy_MA_6h'], row['Occupancy_MA_12h'],
                    row['Occupancy_MA_24h']
                ]

                X = np.array([features], dtype=np.float64)
                X_scaled = scaler.transform(X)
                probs = model.predict_proba(X_scaled)[0]
                pred_occ = probs[0] * 0.15 + probs[1] * 0.50 + probs[2] * 0.85

                test_real.append(real_occ)
                test_pred.append(pred_occ)
                test_errors.append(abs(pred_occ - real_occ))

            # График 1: Scatter plot Реальность vs Прогноз
            fig1 = go.Figure()
            fig1.add_trace(go.Scatter(
                x=test_real,
                y=test_pred,
                mode='markers',
                marker=dict(color=test_errors, colorscale='RdYlGn_r', size=8,
                            colorbar=dict(title="Ошибка")),
                name='Прогнозы'
            ))
            fig1.add_trace(go.Scatter(
                x=[0, 1],
                y=[0, 1],
                mode='lines',
                line=dict(color='red', dash='dash'),
                name='Идеальный прогноз'
            ))
            fig1.update_layout(
                title="Реальная занятость vs Прогноз модели",
                xaxis_title="Реальная занятость",
                yaxis_title="Прогнозируемая занятость",
                height=500
            )
            st.plotly_chart(fig1, use_container_width=True)

            # График 2: Распределение ошибок
            fig2 = go.Figure()
            fig2.add_trace(go.Histogram(
                x=[e * 100 for e in test_errors],
                nbinsx=30,
                marker_color='indianred'
            ))
            fig2.update_layout(
                title="Распределение ошибок прогноза",
                xaxis_title="Абсолютная ошибка (%)",
                yaxis_title="Количество примеров",
                height=400
            )
            st.plotly_chart(fig2, use_container_width=True)

            # График 3: Ошибка по времени суток
            df_test = df.iloc[test_idx].copy()
            df_test['pred_occ'] = test_pred
            df_test['error'] = test_errors

            hourly_error = df_test.groupby('Hour')['error'].mean() * 100

            fig3 = go.Figure()
            fig3.add_trace(go.Bar(
                x=hourly_error.index,
                y=hourly_error.values,
                marker_color='lightblue'
            ))
            fig3.update_layout(
                title="Средняя ошибка по часам",
                xaxis_title="Час",
                yaxis_title="Средняя ошибка (%)",
                height=400
            )
            st.plotly_chart(fig3, use_container_width=True)

            # Метрики
            col1, col2, col3 = st.columns(3)
            with col1:
                mae = np.mean(test_errors) * 100
                st.metric("MAE (Mean Absolute Error)", f"{mae:.2f}%")

            with col2:
                rmse = np.sqrt(np.mean([e ** 2 for e in test_errors])) * 100
                st.metric("RMSE (Root Mean Square Error)", f"{rmse:.2f}%")

            with col3:
                r2 = 1 - (np.sum([(r - p) ** 2 for r, p in zip(test_real, test_pred)]) /
                          np.sum([(r - np.mean(test_real)) ** 2 for r in test_real]))
                st.metric("R² Score", f"{r2:.3f}")

with tab3:
    st.header("📉 Анализ ошибок модели")

    st.markdown("""
    ### Где модель ошибается больше всего?

    Этот раздел поможет понять слабые места модели.
    """)

    if st.button("🔍 Анализировать ошибки"):
        with st.spinner('Анализ ошибок...'):
            np.random.seed(123)
            test_idx = np.random.choice(len(df), size=200, replace=False)

            df_test = df.iloc[test_idx].copy()

            test_pred = []
            test_errors = []

            for idx in test_idx:
                row = df.iloc[idx]
                features = [
                    row['Hour'], row['DayOfWeek'], row['Month'], row['DayOfMonth'],
                    row['Quarter'], row['IsWeekend'], row['Vehicle_Count'],
                    row['Avg_Traffic_Level'], row['Avg_Weather_Temp'],
                    row['Weather_Precipitation'], row['Avg_Parking_Duration'],
                    row['EV_Percentage'], row['Zone_A_Pct'], row['Zone_B_Pct'],
                    row['Zone_C_Pct'], row['Zone_D_Pct'], row['Occupancy_Lag_1h'],
                    row['Occupancy_Lag_2h'], row['Occupancy_Lag_3h'],
                    row['Occupancy_Lag_6h'], row['Occupancy_Lag_12h'],
                    row['Occupancy_Lag_24h'], row['Occupancy_MA_3h'],
                    row['Occupancy_MA_6h'], row['Occupancy_MA_12h'],
                    row['Occupancy_MA_24h']
                ]

                X = np.array([features], dtype=np.float64)
                X_scaled = scaler.transform(X)
                probs = model.predict_proba(X_scaled)[0]
                pred_occ = probs[0] * 0.15 + probs[1] * 0.50 + probs[2] * 0.85

                test_pred.append(pred_occ)
                test_errors.append(abs(pred_occ - row['Occupancy_Rate']))

            df_test['pred_occ'] = test_pred
            df_test['error'] = test_errors

            # Ошибка по дням недели
            day_names_full = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс']
            daily_error = df_test.groupby('DayOfWeek')['error'].mean() * 100

            fig4 = go.Figure()
            fig4.add_trace(go.Bar(
                x=[day_names_full[i] for i in daily_error.index],
                y=daily_error.values,
                marker_color='coral'
            ))
            fig4.update_layout(
                title="Средняя ошибка по дням недели",
                xaxis_title="День недели",
                yaxis_title="Средняя ошибка (%)",
                height=400
            )
            st.plotly_chart(fig4, use_container_width=True)

            # Топ-10 худших прогнозов
            st.markdown("### 🔴 Топ-10 худших прогнозов")
            worst = df_test.nlargest(10, 'error')[
                ['DateTime', 'Hour', 'DayOfWeek', 'Occupancy_Rate', 'pred_occ', 'error']]
            worst['error'] = worst['error'] * 100
            worst['Occupancy_Rate'] = (worst['Occupancy_Rate'] * 100).round(1)
            worst['pred_occ'] = (worst['pred_occ'] * 100).round(1)
            worst.columns = ['Дата', 'Час', 'День недели', 'Реально (%)', 'Прогноз (%)', 'Ошибка (%)']
            st.dataframe(worst, use_container_width=True)

st.sidebar.markdown("---")
st.sidebar.info(f"""
📊 **Статистика модели:**

• Точность: 85.6%
• Датасет: {len(df)} записей
• Период: 2021-2024
• Признаков: 26
""")
